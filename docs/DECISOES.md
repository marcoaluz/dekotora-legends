# Registro de decisões

Mais recente no topo. Toda decisão que muda o design ou a stack entra aqui.

| Data | Decisão | Motivo |
| --- | --- | --- |
| 2026-12-07 · T-630 | **Tutorial guiado (demo e jogo completo), Marco aprovou as recomendadas.** (1) Ensina jogando: o Oyassan fala e o botão certo é destacado; sem telas longas de leitura. (2) Por partes, cada uma na primeira vez em que o jogador chega nela, com **Pular** e rever em Opções; quem já tem progresso salvo não é interrompido. (3) Partes, nesta ordem: corrida (acelerar, frear, virar, vácuo, ultrapassar, dano); resultado; garagem (cabine, baú, peças/equipamentos, pintura); mecânica (motor, turbo, escapamento, conserto); campanha e fretes; 2 a 4 falas curtas por parte. (4) Explica a mecânica de hoje, não a Oficina com níveis (desligada). (5) Só texto; a voz vem depois, com lista para o ElevenLabs. A demo mostra só o que existe nela. | Marco: o jogo não ensina a garagem nem o motor. |
| 2026-12-06 · T-621 | **Corrida intensa, etapa 3 (ajuste pela ferramenta de medição, sem o Marco jogar ainda) e os 6 interruptores da corrida LIGADOS no `flags.tres`.** (a) Trânsito fixo por trecho (pergunta 3): grupos "escada" (carro 60 / ônibus 52 / carro 60 km/h, um por faixa, escalonados 35 m) em `RouteDef.traffic_groups`, 2–3 por rota, entram quando o caminhão da frente chega a 320 m, sem RNG, iguais no servidor (protocolo 40). Medido: NÃO encurta o maior trecho sem disputa (meta ≤ 40 s não fechou); 3 padrões testados, a escada foi a única neutra na vitória, ficou por ser o pedido aprovado e para o Marco julgar jogando (tirar = lista vazia na rota). (b) Erro achado: o chefe com IA de disputa apertava o jogador atravessando a ilha do pedágio na largada; no Difícil (aperta mais cedo) isso o derrubava e o Difícil ficava MAIS FÁCIL que o Normal. Agora aperta uma faixa por vez e nunca para faixa fechada. (c) Fácil (só decisões, linha 0 do `DisputeRules`): na briga pedal e folga de curva ×0,93, agressividade ×0,6, defesa ×0,5, no máximo 1 porta por aproximação; o "pedal em cruzeiro" da tabela aprovada (72/86/97/100%) passou a ser lido (antes não era; efeito medido quase nulo). (d) Curva dos chefes: motor do N2 subiu (Daigo +9%, Reika +7%, Takeshi −4%, Ren −3%, Miyuki +6%), Renji +16%, Daichi +18%. (e) Online a sala classifica as ultrapassagens (limpa/rente/forçada). (f) Atribuição dos commits desta tarefa: Claude Opus 5.5 (o modelo que fez). | PROMPT 32 Parte 2, etapa 3, pedido do Marco "faz a parte 3" (2026-12-05). Números em `docs/CORRIDA_RESULTADO.md` (T-621). |
| 2026-12-05 · T-611 | **Replay de 8 s do melhor momento na tela de resultado (item 9 da etapa 2), atrás de `corrida_cinematica` (desligado = nada anexado, a corrida de antes bit a bit).** (a) Grava só o que foi DESENHADO (nós dos caminhões e dos carros do trânsito + velocidade, inclinação, seta e luz de freio lidos da simulação) a 30 Hz num anel dos últimos 8 s (~130 KB com 4 caminhões e 22 carros); nunca escreve na simulação (teste bit a bit também com o replay tocando). (b) Clipe = 6 s antes e 2 s depois do melhor momento. Notas propostas (ajustáveis na etapa 3): photo-finish 90; sua ultrapassagem 40 (+30 apertada, +15 forçada); o rival passou você 20 (+25 apertada); encostão 25 + 5 por m/s (até +25); batida no trânsito 15; sua chegada 10 (sempre existe: é o que repete se não houve nada). Empate: o mais recente. (c) Toca atrás do painel do resultado com a cena 3D da própria corrida, câmera do resultado (de frente, 3/4, baixa, caminhões no lado esquerdo, a câmera vira até nenhum caminhão passar de 42% da tela) seguindo os dois caminhões do momento; câmera lenta de verdade 0,35× de 0,8 s antes a 0,6 s depois do momento, com rampa de 0,4 s; repete sem parar (1 s parado no fim) até CONTINUAR; sem botão pular (nunca atrasa o CONTINUAR); sem som próprio. (d) "Reduzir efeitos" não desliga o replay (a tabela da seção 6 diz "—" para a câmera lenta do replay). (e) Vale offline e online (grava o que cada cliente desenhou). | Seção 7 e pergunta 13 de `docs/CORRIDA_E_CHEFES.md` (aprovado "sim, mas depois"); câmera, velocidade da câmera lenta, laço e notas não estavam definidos no documento: escolhas provisórias, a confirmar pelo Marco (`docs/CONFERENCIA_MARCO.md`, T-606 item 10). |
| 2026-12-04 · T-606 | **Corrida intensa, etapa 2 (resto): escolhas de implementação, todas atrás de interruptores desligados.** (a) Dois interruptores novos: `corrida_cinematica` (efeitos só de imagem e som) e `corrida_intensa` (tipos de ultrapassagem, pressão, vácuo). (b) Números propostos (ajustáveis na etapa 3): ultrapassagem apertada +2 no combo, forçada −2 (mínimo 1) e **1% de carga** a quem forçou; "momento dramático" = whoosh + som a 0,8× por 0,6 s, no máximo 1 a cada 20 s. (c) "Reduzir efeitos" liga as chaves de efeito da tabela da seção 6 (linhas de velocidade, vibração, faíscas e pausa dramática desligadas; tremor, clarões e efeitos da interface reduzidos); desligar volta cada chave ao padrão. (d) Whoosh provisório = som do Passing mais grave (sem gastar créditos). (e) Online a sala não classifica as ultrapassagens (fica para quando o servidor ligar `PassKinds`). (f) Replay de 8 s fica para a próxima retomada. | Itens da etapa 2 de `docs/CORRIDA_E_CHEFES.md` sem número definido no documento. |
| 2026-12-04 · T-606 | **Corrida intensa, etapa 2 (parte feita).** (a) As peças leves dos rivais comuns (decisão 4) ficam atrás de `ritmo_disputa`, o interruptor dos rivais comuns; os bots do servidor online não mudam. (b) Vozes da disputa: 13 gatilhos novos (`VoiceRules.DISPUTE_TRIGGERS`) que só o cérebro do rival pede (o cérebro só existe com `ritmo_disputa`: desligado, as vozes são as de antes); a voz só lê o que o rival já fez, nunca muda decisão. (c) As vozes do banco reaproveitam falas que já existem (sem áudio novo); cada chefe ganhou 9 falas próprias com a voz dele (perseguição, contato, assinatura, buzina, adaptação; Daichi tem 2 de buzina, uma por fase); os gatilhos novos sem fala própria caem numa fala própria existente parecida. (d) "Percebi o seu jeito" (adapt_*) e a 2ª fase do Daichi tocam sempre (chance 1,0, regra B: o rival avisa que aprendeu). | Decisões 1 e 4 do Marco (T-604) e etapa 2 do PROMPT 32. Medição em `docs/CORRIDA_RESULTADO.md` (Etapa 2). |
| 2026-12-04 · T-604 | **Corrida intensa, 5 decisões da etapa 1.** (1) Fácil: motor do chefe **−5%** só no Fácil (Normal não muda); (2) trânsito fixo por trecho da rota, na etapa 3, depois do Marco jogar; (3) N2 mais difícil que N1 para Reika Nakamura e Miyuki, ajustar na etapa 3; (4) peças decorativas dos rivais comuns pesam o mesmo que as do jogador (como os chefes); (5) Renji e Daichi ficam acima do caminhão de fábrica (motor +14%/+16%, Daichi aderência ×1,03). | Respostas do Marco às perguntas da T-604 (`docs/CORRIDA_RESULTADO.md`). |
| 2026-12-04 · T-601 | **Corrida intensa APROVADA (PROMPT 32): Parte 2 liberada.** Marco: todas as 17 perguntas de `docs/CORRIDA_E_CHEFES.md` como recomendado (2 = b; 7 = a+b), exceto: (5) cada chefe mantém o caminhão que já usa hoje, a física passa a seguir esse caminhão, sem trocar caminhões nem a história; (16) textos e vozes novas juntos (ElevenLabs), não só legenda. Níveis dos chefes: N1 um pouco mais fácil que N2; os dois últimos só têm N1 e são difíceis, o último é o mais difícil. | Quadro de aprovação no topo de `docs/CORRIDA_E_CHEFES.md`. |
| 2026-12-04 · T-600 | **Oficina: demo continua com 4 fases; interruptores e AAB/APK novo (protocolo 39) só depois do Marco testar no PC e no celular.** | Marco aceitou as recomendações da T-600. |
| 2026-12-03 · T-601 | **PROPOSTA (PENDENTE DO MARCO): corrida intensa e chefes com personalidade (PROMPT 32, Parte 1).** Causa da corrida morta: a IA não tem estado para voltar (perseguir/vácuo/atacar) nem para segurar (defender); pedal 86–99%, curva sempre na velocidade segura e espera atrás do trânsito fazem quem fica na frente ir embora; os 7 chefes são, na física, o mesmo caminhão de 12 m (o modelo só entra com mecânica própria) e o N2 fica mais pesado que o N1. Proposta em `docs/CORRIDA_E_CHEFES.md`: estados perseguir/vácuo/atacar/defender/recuperar/bloquear com o mesmo caminhão e a mesma física, modelo recente do jogador (janela 30 s, tetos e esquecimento), 4 perfis de rival comum, caminhão e assinatura por chefe, ZERO assistência numérica, "câmera lenta" só no som/câmera ao vivo e de verdade só no replay. 17 perguntas abertas. Nada do jogo mudou | PROMPT 32 do Marco ("corrida morta": o rival ultrapassado nunca volta). Medição com 7 estilos × 12 fases × 3 sementes em `docs/corrida/` |
| 2026-12-03 · T-600 | **Oficina com níveis IMPLEMENTADA (PROMPT 31, Parte 2), atrás de interruptores desligados.** Marco aprovou as 12 perguntas de `docs/PROGRESSAO.md` "como recomendado": preço ×0,3 (26.000 / 66.000 / 158.000 / 330.000 ¥ com `curva_preco`; base 6.500 / 16.500 / 39.500 / 82.500 ¥ na economia de hoje e na demo); escapes, Som e Buzina só visual/som e vão para a DECORAÇÃO; aba OFICINA no lugar de MECÂNICA; velocidade final fixa 140 km/h; suspensão sem segurar o empurrão do chefe; chefe acompanha (média do jogador − 1 + dificuldade, dentro da faixa da fase); demo = níveis 1 a 3 com a economia antiga; travas N3 f03, N4 f06, N5 f10; sala "igual para todos" = N3; pneu de chuva opção A (nada muda); nomes simples por nível (ex.: "Pneu de estrada", "Turbo pequeno"; a ficha também mostra "Nível 2 → 3"; trocar = só os textos `perf.<categoria>.n<k>` do i18n). Interruptores em `data/economy/flags.tres`: `progressao_desempenho`, `progressao_travas_campanha`, `progressao_sala_igual` (desligados = jogo de antes). Gema, VIP e Passe nunca compram nível (teste `perf_shop_guard_t600`). Barras da Oficina com escala fixa em `data/performance/tuning.tres` (`bar_ref`) e números medidos no `TruckSim`. | Pedido do Marco (progressão para a próxima demo aberta); aprovação escrita no topo de `docs/PROGRESSAO.md`. Tabela final em `docs/BALANCEAMENTO.md` ("Oficina com níveis"). Protocolo 39 (APK e servidor novos para o online) |
| 2026-12-03 · T-593 | **PROPOSTA (PENDENTE DO MARCO): Oficina com níveis (PROMPT 31, Parte 1).** Visual e desempenho separados; 6 categorias (Pneus, Motor, Turbo e escape, Freios, Suspensão, Chassi e proteção), níveis 1 a 5, reusando `eng_i6_std/tuned/v8`, `turbo_none/single/twin`, `tires_sport` (Pneus N3) e `jake_brake` (Freios N2); ganho N1→N5 de 19 a 33% no atributo principal (suspensão mais fraca); preço recomendado ×0,3 dos números do prompt (N2 26.000, N3 66.000, N4 158.000, N5 330.000 ¥ com `curva_preco`) para o casual terminar em ~64 dias; travas N3 f03 / N4 f06 / N5 f10; chefe passa a acompanhar (nível do jogador − 1 dentro da faixa da fase) em vez de copiar o motor +10%; gemas/VIP/Passe nunca compram nível; pneu de chuva: recomendado não mexer (opção A). **Nada mudou no jogo.** Achados: `tires_sport` hoje não tem efeito na pista; velocidade final é 140 km/h fixa para todos; a regra atual do chefe anula a compra de motor. | Pedido do Marco (progressão para a próxima demo aberta). Documentos `docs/PROGRESSAO_ATUAL.md` e `docs/PROGRESSAO.md` (12 perguntas); medições em `game/tools_dev/*_t593.gd`, economia em `docs/economia/oficina_sim.py` |
| 2026-12-02 · T-586 | **Interface maior no celular, num ponto só (`UiScale`).** Pedido do Marco: no celular a garagem e os menus (Opções, Diário, Sair, campos) ficavam pequenos; no PC estava ótimo. O jogo muda o `content_scale_factor` da janela (stretch canvas_items continua): automático = 3,6 / altura da tela em polegadas, entre 1,0 e 1,35 (Xiaomi 2712x1220 ≈ 1,3; tablet e PC = 1,0). A corrida fica sempre 1,0 (HUD e botões de toque já têm escala própria). `UiScaleFit` baixa o fator por tela quando ela não caberia (Campanha e Perfil, feitas para 540 de altura, ficam ~1,04). Opção nova em Opções > Gráficos > **Tamanho da interface** (Automático, 100%, 115%, 130%). Garagem baixa (compacta) usa 4 colunas nas subabas da Decoração e miniaturas menores; banners Opções/Diário/Sair com letra 12. | O PC não muda (Automático = 1,0). Um fator único evita mexer em dezenas de tamanhos de fonte espalhados; a proteção por tela evita botão fora da tela. Alvo de 48 dp em tudo exigiria refazer as telas para celular (fora do escopo). |
| 2026-11-30 · T-536 | **Plano do online aprovado ("ok para todas")**, perguntas da seção 7 de `docs/ONLINE_PLANO.md`: (1) ranqueado com caminhão igualado, peças e caminhões comprados só mudam a aparência nele; (2) online abre sem chat de texto livre (só frases prontas na sala e na guilda, com denunciar e bloquear); texto livre em guilda e geral depois, só 18+; (3) 13 a 17 nunca escrevem texto livre no chat geral, nem com autorização; (4) nota OpenSkill mostrada como Pontos de Ranking e divisões (o site pode dizer ELO); (5) ranqueado aceita 2 pessoas, sem bots; horário fixo só se a fila ficar vazia na pré-temporada; (6) guilda: custa dinheiro do jogo, exige conta Google e 18+, até 30 membros; (7) Supabase Pro e VPS só pagos com as fases 1 a 4 prontas. | Marco 2026-11-30 |
| 2026-11-30 · T-541 | **Minutas legais aceitas e idade no jogo.** O Marco informa que mostrou as minutas de `docs/legal/` ao advogado e que ele está de acordo. Pediu: colocar no jogo o que a Play exige e **perguntar a idade no momento de autenticar a conta**, mostrando as regras do que cada faixa pode fazer (regras da T-491: menor de 13 bloqueado; 13 a 17 com autorização do responsável, online e compras controlados por ele, limite de R$ 100 por mês). A faixa MINUTA sai quando `docs/legal/dados.json` estiver preenchido. | Marco 2026-11-30 |
| 2026-11-30 · T-536 a T-539 | **Online, vendas e ferramentas de teste (Marco).** (1) Haverá **ranked, guildas e bate-papo** local, geral e de guilda (desenho proposto em `docs/ONLINE_PLANO.md`, a decidir). (2) **Compras no PC iguais às do celular**, por provedor de pagamento normal; **a demo não vende**. (3) **Modo de teste (dinheiro infinito, tudo liberado), interruptores e editor de chefes são só do Marco**: valem apenas na build de depuração do jogo completo (`DevAccess`); versão pública (release) e demo nunca têm. APK de depuração entregue a terceiros carrega as ferramentas: para o público, só release. (4) A demo desliga todos os interruptores da loja. | Marco 2026-11-30 |
| 2026-11-30 · T-534/T-535 | **Termos legais e política do Play.** Marco: "o jogo tem que ter os termos tudo certinho; criar todos os necessários para o advogado verificar". Minutas em `docs/legal/` (PT e EN), geradas para o site com faixa **MINUTA** e `noindex` até `revisado_por_advogado`; avisos de terceiros no instalador. Textos descrevem só o que existe hoje. Prazos e prazos de guarda propostos estão no checklist do advogado. Anúncio de 29/10/2026 conferido: nada a mudar no app agora; ações do Marco em `docs/POLITICAS_PLAY_2026-10.md` | Marco 2026-11-30 |
| 2026-11-30 · T-530 a T-533 | **Distribuição (pedido do Marco).** (1) Repositório do código **privado**. (2) Instalador do PC hospedado no **GitHub Releases**; como Releases de repositório privado não baixam sem login, o arquivo vai para um **segundo repositório público só de downloads** (proposta, falta o Marco criar). (3) O visitante baixa o instalador **sem sair do site**; instalador Inno Setup por usuário, nome fixo `ChromeDynasty-Setup.exe`. (4) Botão **Android** abre a Google Play; fluxo de teste fechado por Grupo do Google (grupo > aceitar > instalar) para juntar os testadores exigidos. (5) Site anuncia **ranked e ELO "em breve"** (sem projeto ainda). (6) O jogo **tem assinatura VIP e compras dentro dele**; no site: opcionais e desligadas no teste. | Marco 2026-11-30; detalhes e pendências em `docs/DISTRIBUICAO.md` |
| 2026-11-27 · T-517 | **Site com a identidade do jogo.** (1) Logo = o `ChromeLogo` do jogo com o selo neon 爆走 e a marca "CD", renderizados pelo Godot em PNG transparente (`a/logo-seal-*.webp`, `a/logo-480.webp`, `a/brand-cd-128.webp`); nada de logo redesenhado em CSS. (2) Materiais do kit (DIRECAO_UI) em CSS: aço rebitado, faixa laqueada com seigaiha e kamon do jogo, neon de tubo (1 por tela: o play do trailer no topo, o botão da chamada final), teclas com lâmpada, vidro de LCD, papel de recibo, madeira laqueada (chefes), placa de rodovia (rotas e roadmap). (3) Fontes do jogo (OFL) embutidas em `a/fonts/fonts.css` (base64, carregamento sem bloquear): o Chrome bloqueia arquivo de fonte solto aberto do disco (`file://`), e o Marco abre o site com dois cliques; sem Google Fonts. (4) Trailer no topo em 3 versões (75 s, 15 s, vertical), PT/EN pelo idioma da página, sem `src` até o play. (5) Música só por nome: player removido; os 9 MP3 movidos (não apagados) para `site/chrome-dynasty-site-v3/musicas-fora-do-site/`. (6) Roadmap do site = `ROADMAP_FUTURO.md` (sem datas, preço ou métricas). (7) Fundo do topo = quadro da gravação a04 sem HUD (chuva no viaduto). Diagnóstico: `docs/SITE_ANALISE_T517.md`. | Pedido do Marco: "deixe o site a cara do jogo" + regras de música e roadmap (2026-11-26) |
| 2026-11-27 · T-515 | **Trailer aprovado e músicas liberadas.** (1) Marco: "todas as músicas do jogo são minhas, pago pro Suno" → nenhuma música está mais "a confirmar" (`docs/LICENCAS.md`). (2) Trailer com `f12_daichi`; corrida de 4 caminhões com bots entra com "imagem ilustrativa". (3) O letreiro "KAIDO GARAGE" do galpão da garagem **fica** ("aceito o nome"). Para trocar depois: texto em `blender/scripts/build_garage_env.py` (linha `M.text3d("sign", "KAIDO GARAGE", ...)`), gerar o `garage_hall.glb` de novo no Blender e `godot --headless --path game --import`. (4) Fotos dos 12 caminhões dos chefes aprovadas. | Respostas do Marco (2026-11-27) |
| 2026-11-27 · T-515 | **Vídeo do jogo pelo MODO CINEMA (só build de depuração).** (1) Gravação = Movie Maker do Godot com janela, 2560x1440 a 60 quadros/s (4K testado: 2x mais lento e pesado e sem ganho de detalhe com as texturas do celular e o FSR2). (2) Roteiros JSON editáveis (`tools/cinema/shots/`), piloto = bot de referência da calibração + eventos (buzina, farol alto, faixa, batida), sementes fixas: a mesma gravação sai igual. (3) Código em `game/scripts/cinema/`, fora dos presets de exportação; porta `CinemaHook` abre só com `OS.is_debug_build()` e `--cinema=`; perfil descartável; FPS e modo de teste desligados só na memória. (4) As gravações saem SEM a música do jogo; o trailer usa só trilha com licença confirmada (hoje: as 12 da Campanha) e no site música nunca toca. (5) Caminhão do trailer = o caminhão montado no clipe da garagem ("herói"). (6) Fotos dos chefes na garagem à noite, câmera própria com a mesma lente (28°) e enquadramento automático. (7) Textos do vídeo renderizados pelo Godot (o ffmpeg do PC não tem drawtext). | Pedido do Marco (2026-11-26); detalhes em `docs/VIDEO_PRODUCAO.md` e `docs/TRAILER_ROTEIRO.md` (roteiro esperando aprovação) |
| 2026-11-25 · T-506 | **Sons de motor viram ITENS COMPRÁVEIS; todo caminhão toca o som padrão (SUBSTITUI a ligação cabine → som da T-501/T-505).** Pedido do Marco: "todos os caminhões vão usar o som que está padrão no jogo; estes novos entram como novos para ser comprados; apenas o som cab_curta não entra no jogo pois ficou muito estranho". (1) **Sem compra, ninguém muda de som:** o padrão é o motor "el" da T-404 do motor do caminhão (6 cil., preparado, V8) e o leve do Canter, **sem** a cor da T-501 por cima; a cabine não escolhe mais nada. (2) **5 itens** (`game/data/engine_sounds/<id>.tres`, `EngineSoundItem`; regras `EngineSoundShop`): **Trovão V8** (americana), **Seda Turbo** (jac), **Estradeiro** (flat_wide), **Cano Cantor** (flat_quad), **Marimbondo** (canter); en: V8 Thunder, Silk Turbo, Long Hauler, Singing Pipe, Hornet. Só som: Destaque 0, peso 0, nada na simulação. (3) **Comprado uma vez, é do jogador; a escolha é POR CAMINHÃO** (`engine_sound` entra em `TruckSwap.MECH_FIELDS`, como a buzina; caminhão novo = padrão). (4) **O som comprado toca os loops dele em QUALQUER motor** (o V8 com o "Marimbondo" soa como o Canter; o desempenho é o do motor comprado), com o volume do motor para o qual os loops foram medidos (`CabSoundDef.loops_voice`). A cor da T-501 fica só como **reserva** desse som quando os loops não podem tocar (outro modo em Opções > Áudio, rivais no celular, arquivo faltando) — decisão "o mais simples": nada de código novo. (5) **`curta` (e `chata`) não são itens:** os 10 `el_cab_curta_*.ogg` e os `cabsnd_curta/chata.tres` **ficam no projeto** (nada apagado), fora da lista e da garagem, e a curta sai do pacote Android/Windows por filtro de exportação (`export_presets.cfg`, −0,28 MB). (6) **Venda (proposta, CONFIRMAR com o Marco):** **IENE_OU_GEMA, raridade rara: 30.000 ¥ hoje (curva nova ×8 = 240.000 ¥) ou 250 💎** — mesma tabela das raras (D11); o jogador sem gema compra com ¥ (regra 8.1). Gema só com `loja_gemas` (desligado) e pelo servidor (`shop_buy` oferta `esnd:<id>`); compra real continua travada. (7) **Servidor confere tudo:** ações `buy_engine_sound` / `set_engine_sound` (mesmo caminho das peças), o descritor da corrida vem do perfil do servidor (o cliente não escolhe o som dos outros), som comprado com gema só vale enquanto a carteira do servidor tem `esnd:<id>` (estorno revoga sozinho). Protocolo **38**. (8) **Save:** campos novos opcionais (`engine_sounds`, `engine_sound`; sem campo = padrão), `SAVE_VERSION` igual; valor desconhecido (ex.: "curta") vira padrão na migração. (9) **Contas `tester`:** o papel ainda não existe no código para peça nenhuma (CONTA_LOJA E6); quando existir, vale igual aqui. Hoje o modo de teste do PC (`dev_unlock`) libera todos os sons, como libera os modelos. (10) Interruptor: `cab_sounds` (`data/audio/engine_audio.tres`) agora liga/desliga os sons comprados (`false` = todos tocam o padrão) | Pedido do Marco em 2026-11-25; preço é proposta |
| 2026-11-25 · T-505 | **Som do motor RECRIADO para cada cabine no ElevenLabs (loops próprios), no lugar do ajuste por código da T-501.** As 6 cabines além da padrão (jac, curta, americana, flat_wide, flat_quad e a do Canter) têm 10 loops próprios cada (`game/assets/audio/engines/el_cab_<cabine>_<on|off>_<rpm>.ogg`), gerados com prompts por cabine (`tools/gen_engine_t505.py`) e afinados pelo giro como na T-404 (`tools/el_cab_t505.py`, com um tom por cabine gravado no loop); a **cara chata (padrão) usa os loops do som padrão** (`el_i6_*`, T-404). Regras: (1) os loops da cabine **substituem só o motor padrão** (voz i6) e, no Canter, o motor leve (i4); o **6 cil. preparado e o V8 continuam com o som do motor comprado** (com a cor da T-501 da cabine). (2) Tocam no modo "el" (o padrão) quando os 10 arquivos existem; rivais seguem `el_rivals` (PC sim, celular ainda não). (3) Com os loops próprios tocando, a cor da T-501 cai para `own_fx_scale` (0: nada por cima; a chata soa exatamente como o som padrão). (4) **Reserva = T-501 inteira**: outro modo do som, outro motor, arquivo faltando, rival no celular. `cab_sounds = false` / `-- --cab-sound=off` desligam as duas. Créditos: 1.980 (estimativa 1.560, teto 4.000; reserva de 15.000 das vozes dos chefes intacta). APK: +1,8 MB (60 OGG de 72 kbps, 1,64 MB + relatório). Campos novos em `CabSoundDef`: `loops`, `loops_voice`, `own_fx_scale` (fonte `tools/gen_t501_cab_sounds.py`). | Pedido do Marco (2026-11-25): "eu falei para pegar o som do motor padrão e a gente recriar para as outras cabines para cada um ter o seu próprio som, para diferenciar"; o ajuste por código da T-501 não era o pedido. Fable não usado. Motor comprado manda sobre a cabine para não apagar a diferença de som das peças de motor (alternativa: loops da cabine também com o preparado e o V8 = mais 2 conjuntos por cabine, ~3.000 créditos; não feito). **Confirmar de ouvido** (CONFERENCIA_MARCO, T-505). |
| 2026-11-24 · T-494 | **Prédio da LOJA no pátio do menu + tela da Loja (atrás dos interruptores; `compra_real` continua travado).** (1) **Onde:** à esquerda do pátio, logo depois da loja de conveniência (ドライブイン), com a frente virada para o pátio como ela; prédio próprio montado por código (caixas juntas numa malha só, sem textura nem modelo novo), letreiro neon **LOJA** (en: SHOP), lanternas vermelhas (tema do Passe 1), gema ciano girando no telhado, vitrine com expositores de gema, balcão VIP e cartazes dos kits; nenhuma marca real. (2) **Como se chega:** faixa **LOJA** nova, a última da coluna grande (depois de Corrida rápida); focar leva a câmera ao prédio e as **portas de vidro correm**; confirmar (ou tocar no prédio com a câmera nele) abre a porta. No beta a faixa diz "em breve" e a plaquinha da porta diz **EM BREVE** (com algum interruptor ligado: ABERTO). (3) **Porta:** interruptores desligados = o "Em breve" da T-489 (como antes); ligados = a **tela da Loja** por cima do menu, uma aba por interruptor: **GEMAS** (`loja_gemas`), **VIP** (`vip`: resumo + a tela do VIP da T-496), **KITS DOS CHEFES** (`loja_kits_chefes`), **PASSE** (`passe`) e **EXTRAS** (sempre: vagas, itens só de gema, cabine americana, histórico de compras com RESTAURAR). A porta da Loja também abre só com `vagas_caminhao`. (4) **Peças de ¥ continuam na garagem** (tecla PEÇAS NA GARAGEM; EXTRAS > VER VAGAS NA GARAGEM abre MODELO > VAGAS). (5) **Dinheiro real:** pacotes, Premium e VIP passam pela confirmação (preço, conteúdo fixo, foco no CANCELAR) e depois pela **loja falsa só na versão de depuração offline** ("compra de TESTE, sem cobrança"); a versão final responde "compras com dinheiro de verdade estão desligadas". (6) **Pacote de R$ 250 escondido** enquanto não existir a tela de idade (idade desconhecida = menor, regra da T-491). (7) Kits aparecem com o motivo de não vender (trancado / peças em criação / ajuste de Destaque); nenhum vende ainda. Itens só de gema e americana aparecem "em breve" (não existem como produto). Leituras adotadas (**confirmar**): lugar do prédio, faixa no fim da coluna, lista de EXTRAS. | Marco 2026-11-23 (item 16: "um estabelecimento do lado de fora"); regras da tela na T-494 |
| 2026-11-24 · T-465 | **Acelerar automático construído.** Opção **Acelerar automático** em Opções > Controles > Geral (desligada por padrão, vale para toque, teclado e controle). **Grátis para todos offline** (Campanha, fretes, corrida rápida); **online só com VIP**, conferido pelo cliente no direito `vip` que veio do servidor (`Wallet.keep_server_copy`); com o interruptor `vip` desligado o online não oferece (aviso "só no offline"). Regras técnicas decididas na tarefa: (1) **o freio solta o acelerador** (freio ≥ 5% = acelerador 0; soltou, volta ao fundo), como um piloto automático de carro; sem isso o caminhão freava contra o motor. (2) Só muda o comando local (`LocalInput`); **simulação, `Commands` e protocolo iguais**; o servidor não diferencia (um cliente modificado conseguiria; ganho pequeno, ver medida). (3) Sinais na tela: placa **AUTO** no pedal do acelerador (toque), tag **AUTO** no velocímetro (apaga um pouco ao frear), "ACELERA = AUTO" na dica de controles e uma linha no aviso da largada; sem VIP no online (interruptor ligado) a dica das Opções fica âmbar com a tecla **CONHECER O VIP**. (4) A tela do VIP deixa de mostrar o item com lâmpada âmbar ("em breve"). **Medida com bots** (`tools_dev/measure_auto_throttle_t465.gd`): duelo da Campanha, 3 rotas × 6 sementes, bot difícil dirigindo: **pé no fundo sem nunca frear NÃO perde tempo nas curvas**, chega em média **25,6 s antes** (litoral −17,8, viaduto −32,4, montanha −26,4 s) e vence 17/18 (o bot cuidadoso, 8/18), porque acima da velocidade segura o pneu só raspa e o caminhão padrão nunca escapa da faixa; o preço é a **carga** (sobram 9–19% contra 57–90%) e **mais batidas** (6–9 contra 2–6 por corrida) = menos pagamento e mais conserto. Automático freando como o bot = igual ao manual (+3,0 s; 7/18). Já era assim na T-132 ("acelerando sem tocar" era o mais rápido). Como um polegar segurando o pedal faz o mesmo, o automático não dá vantagem sobre quem segura o pedal; a frase "acelerar no fundo perde tempo nas curvas" (LOJA_PROPOSTA 6.1/6.3) estava errada e foi corrigida. Mudar as curvas para custarem tempo seria outra tarefa (afeta todo mundo). | Marco 2026-11-23 (T-491: grátis offline, só VIP online, freio manual); regras técnicas na T-465 |
| 2026-11-24 · T-496 | **VIP completo, atrás do interruptor `vip` (desligado; `compra_real` continua travado). Com o interruptor desligado o jogo não muda.** Benefícios do Marco (2026-11-23) construídos; regras técnicas decididas na tarefa: (1) **VIP = interruptor ligado + direito `vip` ativo na carteira do SERVIDOR** (o cliente nunca escreve; um save editado não vira VIP). Cancelou ou não renovou = o direito expira e **todos os benefícios param**; o que já foi recebido fica (6.2). (2) **Contadores do servidor dentro da carteira** (`wallet.perks`: atalhos do dia, vale do dia, trocas de nome, visual do mês), para o save editado não zerar. (3) **Vale diário da oficina**: ação de servidor `vip_voucher`, 1 por dia, só peça comum/incomum (peça sem raridade usa a da oficina, pelo preço), conta no teto de 2 atalhos por dia; só online (versão de teste offline roda o mesmo código no perfil local). (4) **2º mecânico**: uma fila por mecânico; ao acabar o VIP, a peça que estava com o 2º termina no tempo normal e as que esperavam vão para o fim da fila do 1º. (5) **Troca de nome pelo servidor** quando `vip` ou `loja_gemas` está ligado: o servidor conta as trocas, exige 30 dias entre elas (**VIP 7**) e cobra os **100 💎 da carteira dele** (o preço continua atrás de `perfil_troca_nome_custo`); online toda troca vai ao servidor, offline só a 1ª (grátis, como antes); com conta, o servidor grava o nome no banco sem a regra de 30 dias do banco (já conferiu a espera). Leitura adotada (confirmar): **o VIP também paga os 100 💎**. (6) **Modo foto só para VIP**: foto 3840 px no lado maior, sem interface; cartão 1920x1080 com nome, caminhão, Destaque, Fama e selo; "sem marca" lido como sem marca d'água/interface (não há versão com marca para quem não é VIP: a tecla FOTO abre a tela do VIP). Salva em `user://photos/`; COMPARTILHAR = o "salvar como" do sistema. (7) **+5 montagens** (15 de cada); ao cancelar ficam para ver e carregar, substituir pelo mesmo nome continua. (8) **Visual do mês**: lista em `vip.tres` (proposta: os 6 itens de interior só de gema, nov/2026 a abr/2027; o Marco escolhe), recebido pelo servidor, **nunca se vende** (não vira ¥) e fica ao cancelar. (9) **Selo** no Perfil, com chave para esconder; não vai para os outros jogadores (protocolo não mudou). (10) Telas: tela do VIP por cima da tela atual (`ShopEntry.open("vip")`), tecla FOTO na garagem, tecla VIP no Perfil, vale e 2º mecânico na ficha REPARO. Versão de depuração offline: LIGAR / ENCERRAR VIP DE TESTE (loja falsa, sem cobrança). Fora daqui: +1 vaga (T-493), acelerar automático online (T-465). | Marco 2026-11-23 (benefícios, preço R$ 14,99); regras técnicas na T-496 |
| 2026-11-24 · T-501 | **Som do motor de cada cabine, DERIVADO do som principal (T-404), sem áudio novo.** Cada uma das 7 cabines (chata, jac, curta, americana, flat_wide, flat_quad e a do Canter) tem um perfil de dados `game/data/audio/cabsnd_<cabine>.tres` (`CabSoundDef`, fonte `tools/gen_t501_cab_sounds.py`) aplicado em tempo de execução: tom por faixa de giro (semitons na lenta e no corte), cor somada ao equalizador do escape (T-347), abafador (x passa-baixa) e ressonância, aspereza (distorção no PC; EQ no celular), equilíbrio acelerando/soltando, escape aberto, turbina, volume, e ronco grave uma oitava abaixo (só o caminhão do jogador, barramento `EngineSub`). Personalidades: chata abafada e encorpada; japonesa alta fina e rápida; curta nervosa e anasalada; americana grave, rouca e com rugido; plana larga redonda com grave de estrada; plana de 4 faróis metálica de obra; Canter leve e zunida (quadro em `docs/audio_t501/perfis.md`). O som vem da cabine do caminhão em uso: corrida = principal (`truck_descriptor`), garagem = caminhão em edição, rivais = a cabine que mostram (online pelo descritor, sem protocolo novo). **Fallback = som de antes**: descritor sem cabine, cabine sem arquivo, `cab_sounds = false` em `engine_audio.tres` ou `-- --cab-sound=off`; o modo "old" (ElevenLabs antigo) não usa cabine. Pacote Android: +0 MB de áudio (7 .tres, ~5 KB). A cara chata (padrão dos perfis) também muda um pouco: fica mais abafada. | Pedido do Marco (2026-11-24): "criar novos sons com base no som principal, só que diferenciando para cada cabine"; sem ElevenLabs e sem o modelo Fable (Fable só valeu para a T-404). Tempo de execução = zero MB no APK e ajuste por número, sem regravar. **Confirmar de ouvido** (CONFERENCIA_MARCO, T-501). |
| 2026-11-24 · T-500 | **Vagas de caminhão revistas (SUBSTITUI a definição de caminhão da T-493; tudo continua atrás de `vagas_caminhao`, desligado).** (1) **Caminhão = CABINE + BAÚ**, cada um com seu tamanho/tipo (o baú é o modelo de carga: médio, leve, longo, Canter, graneleira e os 5 de homenagem). Regra escolhida pelo Marco, **"peças únicas por vaga"**: cada cabine PAGA e cada baú PAGO é uma unidade que fica em UM caminhão por vez; os **grátis são ilimitados** (hoje todas as cabines são grátis, então só os baús de homenagem contam; preço de cabine = `catalog.tres` `truck_cab_yen`, vazio). Dois caminhões com o mesmo baú pago = dois baús comprados. Trocar só o tamanho = outro baú, **a cabine fica**; trocar a cabine = outra cabine, **o baú fica**. **Compatibilidade (regra simples):** qualquer cabine serve em qualquer baú, menos o **Canter**, que já vem com a cabine dele (não usa unidade de cabine). (2) **Editar qualquer caminhão sem torná-lo principal.** Dois ponteiros: **principal** = só o caminhão da corrida; **em edição** = o caminhão que está nos campos de sempre do perfil (toda a garagem edita ele, igual no servidor). O descritor da corrida é sempre o do principal (também no servidor); ao sair da garagem e ao carregar o perfil a edição volta ao principal. Protocolo e `SAVE_VERSION` **não mudaram** (ações novas `fleet_edit` e `fleet_buy` pelo `c_action`; a frota tem versão própria, `schema` 1 → 2, migrada sozinha). (3) **Mecânica separada por caminhão** (motor, turbo, escape, freio-motor, pneus esportivos, buzina escolhida). Os itens comprados continuam do jogador (como as peças: um motor comprado pode ir em mais de um caminhão); a saúde do motor/direção continua do jogador. **Migração:** o principal fica com a mecânica do perfil e os outros caminhões criados pela migração ganham uma **cópia** dela (até hoje a mecânica era uma só, então cada caminhão continua andando igual a ontem e nada é criado); caminhão novo depois disso sai **de fábrica**. Cortesia mantida: quem já tinha baús pagos fica com todos (1 unidade cada), nada é tirado. VIP: o trancado agora é marcado por vaga (dois caminhões podem ter o mesmo baú grátis); caminhão trancado não é editado nem vira principal. | Respostas do Marco em 2026-11-24 (T-500); regras técnicas (compatibilidade, cópia da mecânica, ponteiro de edição) decididas na tarefa |
| 2026-11-23 · T-493 | **Vagas de caminhão: o que é "um caminhão" e as regras técnicas** (tudo atrás de `vagas_caminhao`, desligado). **Um caminhão = um modelo de carga numa vaga, com a cabine e a montagem dele** (a carga usa a montagem por modelo da T-273, `builds.body`; a cabine e a montagem da cabine viajam com o caminhão: dois caminhões com a mesma cabine não dividem peças). Um caminhão por modelo. O **principal** é o caminhão dos campos de sempre do perfil (body, cab, installed...): corrida, rede e servidor não mudaram. Os modelos grátis (base, leve, longo, Canter, graneleira) não são caminhões sozinhos: são os modelos que qualquer caminhão pode usar; escolher outro modelo em MODELO > Carroceria troca o modelo do principal (como hoje) ou, se o modelo já está em outra vaga, faz aquele caminhão virar o principal. **Migração (cortesia):** na 1ª vez com o interruptor ligado, o caminhão em uso + cada modelo pago já comprado viram caminhões; mais que 1 = as primeiras N vagas ficam abertas para sempre (nada é tirado). Vaga de gema = item da carteira `slot:truck:<n>` (servidor, estorno tira a vaga e o caminhão fica trancado, nunca apagado). **VIP acabou:** fica trancado por padrão o caminhão usado há mais tempo (a proposta da LOJA_PROPOSTA 6.2) e a garagem pergunta qual o jogador quer trancar; trancado não vira principal, volta ao assinar ou ao liberar uma vaga. Tirar um caminhão da vaga guarda a cabine e a montagem dele (pondo de volta, volta igual). **Editar** = editar o principal (o caminhão de outra vaga é visto na plataforma com DEFINIR COMO PRINCIPAL; para editar, define-se como principal). Peças continuam do jogador (uma peça comprada pode estar montada em mais de um caminhão, como nas montagens salvas). Mecânica (motor, turbo, escape) continua do perfil, igual para todos os caminhões. | T-493 (Marco deixou a definição técnica para a tarefa); confirmar com o Marco a leitura de editar e da mecânica |
| 2026-11-23 · T-491 | **Loja: respostas do Marco aos 17 itens (blocos A–F).** (A) **Vagas de caminhão:** 1 grátis; quem já tem mais fica com todos (cortesia); 2 vagas com gema (~800 e ~1.500 💎); teto **3 sem VIP, 4 com VIP**; ao cancelar o VIP o jogador escolhe qual caminhão fica trancado. (B) **Destaque:** "o que se ganha jogando pode passar do teto; o que se compra nunca" (pinturas-prêmio ficam; kits do Renji/Daichi cortados ao teto; itens só visuais com Destaque típico: deques do Passe 30, rodas 16, banco/rádio 14). (C) **Kits:** opção D nos chefes 1–5 (1 peça-assinatura nova + 3 variantes com brasão), kit **500 💎**; Renji 1.200 (alt. 900), Daichi 1.300 (alt. 1.000); avulsa 200 💎 só na tela do kit; libera na 1ª vitória (pinturas grátis na 2ª), Daichi com a Campanha completa. (D) **Passe Premium só com dinheiro real, US$ 9,99** (substitui US$ 7,99 da T-488; em reais **R$ 49,99**, 2ª resposta do Marco no mesmo dia); temporada 1 "Festival das Lanternas", 8 semanas, 50 níveis; **peças de cada temporada nova feitas na Meshy**; gemas grátis 350+325+150; gema só em raras/lendárias (250/450). (E) **VIP:** +1 vaga, **acelerar automático só no ONLINE** (nos modos offline continua grátis para todos: **muda a T-488**, que liberava em todos os modos), vale diário de oficina, troca de nome sem esperar (1 por semana), modo foto; mantidos da proposta 2º mecânico, +5 montagens, visual do mês, selo; **preço R$ 14,99 por mês** (US$ 2,99 de referência; 2ª resposta do Marco no mesmo dia). (F) **Menores:** <13 bloqueados; 13–17 compras desligadas até o responsável autorizar, limite R$ 100/mês, pacote de R$ 250 escondido; **advogado antes de ligar qualquer compra**; preços em **R$ redondos**; **a Loja é um prédio no cenário** (gemas, VIP, kits, Passe e extras; peças de ¥ continuam na garagem: confirmar); **troca de nome 1ª grátis, depois 100 💎**. Dados ajustados atrás dos interruptores (`compra_real` continua travado); tarefas T-493 a T-496 + T-465 reescopada. **Achado:** o jogo ainda não tem acelerar automático em modo nenhum (só `--autoplay` de depuração). **Só o Marco:** perfil de pagamentos no Play Console, plugin oficial de cobrança, preços finais, 1ª temporada | Respostas do Marco em 2026-11-23 (T-491). Detalhes: `docs/LOJA_PROPOSTA.md`, "Decisões do Marco (T-491)" |
| 2026-11-21 · T-489 — carteira em `profile.wallet` com versão própria (SAVE_VERSION continua 2); estorno revoga só itens comprados com gema PAGA e o resto sai das gemas grátis; compra por gema respeita a Fama mínima; item pago acima do teto da loja (peso/durabilidade/Destaque) não ganha preço em gema; peça de gema não se vende; `compra_real` travado desligado no código; (regras (a)(b)(c) aguardam confirmação do Marco) | Implementação da T-489 (código); regras (a)(b)(c) pendentes de confirmação do Marco |
| 2026-11-21 · T-489 | **Loja, gemas, Passe, VIP e vagas de caminhão NÃO entram no beta: lá aparece só "Em breve"** (flags desligadas; compra_real sempre desligada). A implementação completa é feita atrás de flags para o jogo real. | Marco (2026-11-21) |
| 2026-11-19 · T-488 | **Loja, parte 2: respostas do Marco às perguntas da seção 9 do `docs/LOJA_PROPOSTA.md`** (nada implementado). **Decididas pelo Marco:** (1) **acelerar automático grátis para todos, em todos os modos** (online também); sai do VIP; a T-465 muda de escopo (sem `VipProvider` nem flag de VIP). (2) **Passe:** quem terminou o Passe passa a ganhar **só iene**; proposta de número: nível de bônus = 2.500 ¥ a cada 600 XP depois do 50, mesmo teto diário; o Passe não vence e nada que foi ganho se perde. (3) **Passe Premium:** resposta "sim" lida como **US$ 7,99 / R$ 39,90**, só com dinheiro real (sai a opção 800 💎) — **confirmar**. **Decididas por sugestão** ("pode aplicar suas sugestões e me informa depois"): (4) estorno de pacote de gemas **revoga** os itens comprados com elas (os mais recentes, até o saldo voltar a zero; atalho de tempo usado não volta; gasta grátis antes das pagas) — substitui `CONTA_LOJA.md` (d); (5) **gema nunca recupera pagamento** (`recover_pay` só por anúncio). **Pendentes com recomendação:** Destaque ("o que se ganha jogando pode passar do teto; o que se compra nunca", seção 1.3.1), peças dos chefes 1–5 (opção D mista, seção 2.4), benefício do VIP no lugar do acelerar automático (vale diário de oficina) e preço do VIP (US$ 2,99/mês), menores (`docs/TERMOS_LEGAIS.md`), demo sem dinheiro real (`docs/LOJA_LACUNAS_E_DEMO.md`). | Respostas do Marco em 2026-11-19 (T-488) |
| 2026-11-19 · T-487 | **Proposta da loja (gemas, Passe, VIP, kits dos chefes) em `docs/LOJA_PROPOSTA.md` — PENDENTE DO MARCO.** Cinco tipos de venda (SÓ_IENE, IENE_OU_GEMA, SÓ_GEMA, KIT_CHEFE, PASSE), mecânica e carrocerias só com ¥, gema = tempo ou visual, nada aleatório pago, gemas grátis 825 por temporada nos 3 perfis do simulador da T-432, Passe T1 de 50 níveis, VIP só conveniência. Muda 3 pontos já escritos (peça rara/lendária também por gema, estorno revoga item, preço do Passe): o Marco respondeu parte na T-488 (linha acima). | Pedido do Marco (T-487); só desenho |
| 2026-11-17 · T-457 | **Pacote Android `com.gdm.chromedynasty` (decisão do Marco; estúdio GameDev.M / GDM) e Google NATIVO no celular.** (1) `package/unique_name` trocado de `com.marco.kaidobakuso` para `com.gdm.chromedynasty`: é outro app no Android (o antigo continua instalado; o save local não migra sozinho). (2) "Entrar com Google" no Android usa a janela de contas do próprio celular (Credential Manager) por um plugin Android PRÓPRIO em Java (`android_plugins/gdm_google_sign_in`, ~200 linhas), que devolve o ID token; o jogo troca no Supabase (`grant_type=id_token`) com nonce (Google recebe SHA-256 do nonce, Supabase recebe o nonce cru). Sem configuração ou com falha, volta sozinho ao navegador (T-456); cancelar não abre o navegador; login nunca obrigatório. `android_google` padrão = `native`. (3) Exportação Android passou a usar o Gradle (`use_gradle_build=true`; Min SDK 26 / Target SDK 36 reais; arm64), exigido por plugins Android; cache do Gradle no D:. | Marco pediu login nativo, sem navegador. Plugins prontos (NiqueWrld e zt-pawer GodotGoogleSignIn) não aceitam nonce e não têm versão publicada; o de Rust exige outro compilador. Código próprio: pequeno, auditável, com nonce, sem dependência de terceiros além das bibliotecas do Google. Custo: exportação com Gradle (mais lenta, baixa dependências na 1ª vez). |
| 2026-11-17 · T-456 (técnico) | **Login no jogo, técnico, sem mudança de design:** (a) o `c_hello` com token também leva código e perfil, para servir a servidor com e sem conta; protocolo continua 35. (b) Cadastro e troca de nome vão ao servidor pelo `c_action` existente (`account_onboard` e `account_rename`). (c) A volta do login pelo navegador usa `127.0.0.1:47365` e `47366`, que precisam estar nos Redirect URLs do Supabase. (d) Google no Android pelo navegador até existir o nome do pacote; o fluxo nativo fica isolado em `GoogleLogin` | Registro técnico da T-456 (commits 3148c52e a dee03be6), sem mudança de design. Detalhes: `docs/conta/README.md`, seção "Login no jogo (T-456)" |
| 2026-11-17 · T-456 | **Conta e loja: respostas do Marco às perguntas de `docs/CONTA_LOJA.md` (j).** (1) Cabine paga = americana; baú pequeno grátis. (2) Preços em dólar (padrão EUA): americana US$ 4,99, pinturas US$ 1,99, buzinas US$ 0,99, 100 gemas US$ 0,99, **passe de temporada US$ 29,99**. (3) Caminhão inicial: o jogador escolhe entre **baú pequeno e baú médio**, ambos grátis; os outros vêm com ¥ e Fama. (4) Americana aparece com cadeado na escolha de cabine. (5) Test-drive da americana em corrida rápida: sim. (6) Nome pode repetir (#número), troca grátis 1 vez e depois 1 a cada 30 dias. (7) Login: convidado + Google, sem senha própria. (8) Contas `tester`: liberam o que é pago (americana, pinturas, buzinas), **sem ¥ nem Fama extras**; o `admin` (Marco) mantém modo de teste com tudo. (13) PC não vende por enquanto; usa o que a conta comprou no celular (compra no PC fica para depois, precisa de outro meio de pagamento). (16) Teto de 2 atalhos de gema por dia. (10) Nome do pacote definitivo desde o início (**nome ainda a informar**). (11) Pessoa física. (12) Público 13+. (14) Cabines novas da Meshy: depois da Demo. (15) Licenças dos modelos de terceiros: **afirmadas pelo Marco** (guardar comprovantes). Supabase: login anônimo, Manual linking, Google provider e Secret key já ligados pelo Marco | Decisão do Marco em 2026-11-17 |
| 2026-11-17 · T-450 | **Segunda parte do teto: POR CIMA que funciona (RoofPerch) e ficha que mostra a posição real.** Causa: a ficha da garagem mostrava a posição PEDIDA, não a real, e deques sem face plana (Deque com sobrancelhas neon e Capa de teto com 3 luzes) mandavam a peça POR BAIXO em silêncio. Decisão: (1) **RoofPerch**: nesses deques, o baú ou cilindro vai POR CIMA, em 4 pés cromados acima do ponto mais alto; deque em cima deles continua proibido. (2) A ficha acende a posição REAL; quando a posição pedida não cabe, a opção fica apagada mas clicável e o aviso explica o motivo (não aceita peça em cima / passa da altura desta cabine / não vai em cima desta peça). (3) **7 peças novas de teto** (PROPOSTA de preço e Destaque, tabela em `docs/BALANCEAMENTO.md`, seção "Segunda parte do teto, leva 2 (T-450)"): Caixa de lâmpadas, Cornetas de teto, Trio de cilindros cromados, Fileira de cilindros em pé, Quatro canhões de luz, Bagageiro cromado com faróis, Baú com letreiro aceso. (4) **Protocolo de rede 35.** Perguntas ao Marco em `docs/CONFERENCIA_MARCO.md` (seção T-450) | Causa e conserto nos commits ce681dce (conserto), c160de25 (7 peças novas, textos, testes e capturas) e 04b3f056 (quadro/log). Arquivos: `game/scripts/truck/roof_perch.gd` (novo), `roof_box.gd` (`why_not`), `deck_stack.gd`, `socket_seat.gd`, `crest_stack.gd`; `game/scripts/ui/garage_roof_box.gd`; `blender/scripts/build_t450_parts.py` |
| 2026-11-17 | **Pórtico de chegada estilo Dekotora feito por código (T-446).** Sem textura e sem luz real. Cromo falso por shader (reflexo de um degradê do céu), lâmpadas em sequência, palavra pelo idioma (`race.arrival_gate`), brasão com `game.title`, ゴール só nos andons (escrita japonesa permitida no mundo, regra T-309). Custo: +4/+5 chamadas de desenho, ~6,7 mil triângulos. Perguntas ao Marco em `docs/CONFERENCIA_MARCO.md` (seção T-446) | Pedido do Marco (2026-11-17); commit 3a941bf6. Arquivos: `game/scripts/road3d/finish_gantry.gd`, `finish_gantry_look.gd`, `gantry_mesh.gd` |
| 2026-11-17 | **Conta e loja decididas pelo Marco (T-443, sobre a T-441):** (1) **APROVADO: Supabase** (opção B, PostgreSQL + Supabase Auth) no lugar do SQLite (opção A) para contas, direitos de compra e gemas; o servidor Godot continua fazendo a corrida e **valida o login** (confere o JWT do Supabase). (2) **APROVADO: exclusão de conta em 7 dias** (o recomendado). (3) **Login: no PC, entrar com Google pelo navegador** (sai "vincular com o celular"); **no celular (Android), entrar com Google Play (Play Games) ou com a conta Google**. **Pendente:** colar e rodar `docs/conta/supabase_schema.sql` no painel do Supabase (ainda não aplicado) | Decisão do Marco em 2026-11-17. Detalhes: `docs/CONTA_LOJA.md`, seção "Decisão: Supabase"; perguntas respondidas em `docs/CONFERENCIA_MARCO.md`, seção "T-441 (Supabase)" |
| 2026-11-16 | **Conta, save e loja no Supabase (T-441) — PROPOSTA (aprovada em 2026-11-17, ver a linha acima).** Identidade = Supabase Auth (`auth.users`): Google + convidado por login anônimo, que vira Google com `linkIdentity` (o id não muda). Sem tabelas próprias de senha, sessão ou identidade. Tabelas em `public`: `player_profiles`, `player_saves`, `products`, `product_grants`, `purchases` (recibo único), `entitlements`, `gem_ledger`, `account_deletion_requests`, `audit_log` e `game_config`. RLS em todas; o cliente só lê o que é dele; save, direitos, compras e gemas são escritos só pelo servidor Godot (chave secreta) pelas funções `srv_*`, uma transação por chamada; o servidor confere o JWT do Supabase antes de agir. Leitura pública só de nome, #número e personagem (`public_players`). Seed: produtos desligados e preços "a confirmar"; baú pequeno (`leve`) grátis como caminhão inicial. **Ainda não aplicado** (o coordenador aplica no painel). Muda a stack: mais um serviço de terceiro, e plano pago antes de vender | Pedido do Marco (projeto Supabase criado). Arquivos: `docs/conta/` (`supabase_schema.sql`, `supabase_checagens.sql`, `README.md`); resumo em `docs/CONTA_LOJA.md`, seção "Decisão: Supabase" |
| 2026-11-16 | **Guardião do duelo por chefe e por piloto (T-441, pedido do Marco) — A CONFERIR PELO MARCO.** Cada chefe tem a sua arte atrás do caminhão na abertura do duelo: 1 Daigo = dragão vermelho, 2 Reika Nakamura = ursinho punk com X no olho, 3 Takeshi = tigre branco, 4 Ren = fênix azul, 5 Miyuki = cerejeira, 6 Renji = dragão ancestral grafite/jade, 7 Daichi = máscaras Hannya e Oni. Jogador: Kaito = lobo do trovão, Aiko = kitsune de nove caudas (propostas do Claude). Rival comum, online e piloto não escolhido continuam com Raijin/Fujin. Letreiros DUELO/DUEL/対決 refeitos em 3D. Tabela em `DuelGuardians` (`game/scripts/road3d/duel_guardians.gd`) | Marco pediu arte mais bonita e em relevo, uma por chefe |
| 2026-11-16 | **Encosto lateral entre caminhões quase não estraga peça (T-436, opção a do Marco).** Dano das peças × `Collision.side_damage_mult(força)`: 0,08 até 7 m/s (troca de faixa encostando), cheio a partir de 11 m/s (≈25 km/h de diferença trocando de faixa, ou os dois entrando), linear entre os dois; o risco nos murais segue a mesma fração (`TruckSim.side_scuff`). Empurrão, perda de carga por batida, frente/traseira e trânsito iguais. **Protocolo 34**. Linha "as batidas custaram: ¥ de carga + N peças na oficina (~tempo)" no resultado, só com `reparo_tempo`. **A CONFIRMAR PELO MARCO:** frete ×0,27 (o casual ficou 12% mais rápido: 51 dias em vez de 58; NÃO aplicado). | Decisão do Marco (2026-11-16) na pergunta 1 da T-434; números em `docs/BALANCEAMENTO.md` (T-436) |
| 2026-11-16 | **Economia nova implementada atrás de 6 interruptores, todos DESLIGADOS (T-434).** O jogo só muda quando o interruptor é ligado. Interruptores em `game/data/economy/flags.tres`: `combustivel`, `reparo_tempo`, `curva_preco`, `estrelas`, `ganchos_anuncio`, `ganchos_gemas`. Regras: (1) **save versão 2**, com migração do save versão 1; (2) **venda = 50% do que foi pago**; (3) **oficina com um mecânico e fila**; a peça que está na oficina fica fora do caminhão; (4) **relógio**: o tempo do jogo segue o relógio interno com o jogo aberto; nunca volta e nunca dá tempo extra; (5) **bônus do dia** como no simulador: vale até a 4ª vitória do dia, inclusive derrotas que pagam 25%; (6) **prazo estourado paga 0** (`timeout_pay` em `game/data/economy/params.tres`); (7) **Fama nova e Destaque mínimo de fase** dentro de `curva_preco`; (8) **online continua na economia antiga** até o servidor ganhar os interruptores (P64). **A CONFIRMAR PELO MARCO:** (a) bônus do dia; (b) prazo estourado paga 0; (c) Fama nova e Destaque mínimo de fase. | Aprovação do Marco da proposta T-432 (`docs/ECONOMIA.md`, 2026-11-16) e pedido de implementar atrás de interruptores (T-434). Perguntas em `docs/CONFERENCIA_MARCO.md`, seção T-434 |
| 2026-11-11 | **T-354 etapa 2 — DECISÕES DO MARCO (as 3 recomendações).** (1) **Corrida rápida com trecho e clima**: o menu CORRIDA RÁPIDA abre uma tela (`QuickRacePicker`) com Trecho (Treino = a pista de sempre + os trechos já liberados pela Fama) e Clima (horário do trecho, noite, noite com chuva, dia, entardecer); continua 1 + 3 bots, sem rival, sem prazo, frete fixo de 25.000 ¥, **não grava recorde nem conta encontro com o rival** (`GameState.pending_quick`). O frete do Mercado **não** sorteia clima. Isso muda a linha "Corrida rápida (sem rota)" do GDD. (2) **Recordes com comprimento**: cada recorde novo guarda o comprimento do trecho (`best_len`); recorde sem ele ou de outro comprimento (trecho curto de antes) fica **escondido** (não aparece nem compete) e, quando um recorde novo entra, o antigo fica guardado em `old_best` ({time, len}); nada é apagado; vale para `routes_done` e para as etapas da Campanha (`RaceRecord.store`). (3) **Pagamento +50%** só em dinheiro: frete 30.000 / 45.000 / 67.500 ¥ e prêmio da 1ª vitória 12.000 / 18.000 / 24.000 / 60.000 ¥ (chefe); a Fama não mudou (libera trechos e rivais no mesmo ritmo); como as corridas ficaram 1,6–2,4× mais longas, o dinheiro por minuto caiu. Contratos já guardados no perfil pagam o valor antigo até o quadro renovar. | Pedido do Marco (respostas da T-354). Testes `tests/test_quick_race_t354.gd` |
| 2026-11-10 | **Climas e trechos mais longos (T-354, etapa 1) — A CONFERIR PELO MARCO.** (1) **4 climas** iguais nos 3 trechos (3 × 4 = 12): noite, noite com chuva, dia, entardecer (`RaceClimate`, `game/scripts/data/race_climate.gd`; "noite com chuva" = preset `night` + chuva). Sem escolha vale a hora do trecho (Litoral = entardecer, Viaduto = noite, Montanha = dia). **A Campanha não mudou**: ordem Litoral, Viaduto, Montanha, chefe Ryū na Montanha à noite; cada etapa manda na sua hora, sem chuva. Onde escolher hoje: sala online (regra nova "Clima", protocolo 33), teste rápido do Modo Criador (+ "Noite com chuva") e `-- --climate=`. A opção antiga "Chuva" continua ligando chuva em qualquer corrida. (2) **Durações** (corrida média dos bots, sem eventos): Montanha 4.400 m ≈ 3:27, Litoral 6.250 m ≈ 3:55, Viaduto 7.150 m ≈ 4:52 (com os eventos da pista, alguns segundos a mais) (antes 2.800 / 3.000 / 2.750 m ≈ 2:17 / 2:06 / 2:07). Os trechos antigos ficaram iguais; o novo vem DEPOIS deles (curvas, subidas e 1 evento fixo novo em cada; curva fechada nunca logo depois de reta longa, senão o caminhão no talo sai da faixa); Eventos sorteados continuam 1 por corrida. Os maciços nevados do horizonte agora se dissolvem na cor do horizonte entre 6,9 e 7,9 km da câmera (`MassifLook.FADE_FAR`), senão o corte da câmera (8 km) fatiava o maciço do fim do trecho longo visto do começo. Prazos na mesma proporção de antes: 248 / 303 / 228 s. Contrato antigo guardado no perfil com o prazo curto usa o prazo de hoje (só leitura, `Contracts.deadline_of`). **Pendentes do Marco**: onde o jogador escolhe o clima fora da sala online (corrida rápida hoje é "sem rota"; num trecho ela vira duelo com o rival e grava encontro/recorde); recordes antigos dos trechos curtos; pagamento das corridas mais longas. | Pedido do Marco (T-354). Medidas: `tools_dev/measure_section_times.gd -- --seeds=3`; testes `tests/test_climate_t354.gd` |
| 2026-11-06 | **Prédio grande e garagem nova no menu (T-329, etapa 2 da T-323) — A CONFERIR PELO MARCO.** Pedido do Marco: "pode criar prédio grande e colocar a garagem nova". **Prédio grande** = "IBuilding49" virou o centro de distribuição da transportadora fictícia 丸八運輸 (a mesma da casinha de Fretes), ao fundo, ATRÁS DA CASINHA (não atrás do drive-in, como no protótipo T-315: lá a faixa de janelas acesas ficava exatamente atrás do neon ドライブイン e apagava o letreiro); faixa dupla de janelas acesas (quente/fria/persiana/apagada sorteadas por janela, semente fixa), luminárias de parede e letreiro luminoso 丸八運輸 no telhado (mundo, T-309). **Garagem nova** = galpão "Warehouse" (versão limpa) no lugar da oficina de caixas, mesma fachada (x = 16): 2 portas de enrolar que sobem juntas com o foco em GARAGEM, oficina acesa por dentro (piso de epóxi com faixas, elevador de 2 colunas, armários vermelhos, painel de ferramentas, estantes do Storage Solutions, compressor, pneus, para-choque cromado e barra de luzes à venda, quadro 安全第一), letreiro 整備工場 dourado e tubo de neon ciano no beiral. Câmera da Garagem: a fachada inteira (as 2 portas), 21 m. Qualidade: luz de dentro mais forte sem a luz rebatida do Ultra (ganho 2,6 Baixa/Média, 1,6 Alta, 1,0 Ultra); Baixa sem a luz do prédio. Peso no APK +2,68 MB (teste próprio < 3,2 MB; o da T-323 continua < 4 MB; total dos objetos do menu 5,9 MB). `-- --no-t329` = menu da T-323; `-- --no-t323` = caixas antigas | Pedido do Marco (T-329). Prints `docs/capturas_t329/` (antes × depois), medidas `docs/capturas_t329/medidas.txt`, créditos `docs/CREDITOS_MENU_OBJETOS.md` |
| 2026-11-06 | **Objetos do menu liberados e usados (T-323, resolve a proposta T-315) — A CONFERIR PELO MARCO.** O Marco liberou os 4 pacotes de `docs/Referencias/Menu - Objetos` ("são livres") e autorizou a linha `docs/Referencias/Menu - Objetos/` no `.gitignore` (feito): os brutos (FBX, texturas 8K) nunca vão para o Git nem para o APK; o jogo recebe só `.glb` reduzidos e atlas de 1024 px gerados por `blender/scripts/build_t323_menu.py`. Seguido o ★ da T-315 (opção B, etapa 1, só os lugares pedidos): **casinha de Fretes** de chapa com letreiro aceso 運送受付 (letreiro do MUNDO, permitido pela regra T-309), janela com balcão, pastas, monitor, relógio, prancheta, tubo fluorescente que pisca e, em volta, paletes/caixotes/tambores/caçamba/ar-condicionado do pacote "Industrial Map"; **atendente** dentro (o "Homem" de `docs/Modelos/Homem` com jaqueta, calça e boné de transportadora por script, ~9 mil triângulos, 3 clipes: idle de 5 s, aceno quando a câmera chega, reverência quando o mercado abre; a cabeça segue a câmera até 50°); **loja** atrás da mesa do mapa com estantes do pacote "Storage Solutions" cheias de mercadoria, cartazes (トラック用品/大特価, mundo), e no terraço mesa de madeira, mapa de papel de Kantō com as estradas da Campanha a caneta, cinzeiro com fumaça, banquetas, luminária pendurada e piso de lajotas. "Warehouse" e "IBuilding49" não entraram nesta etapa (peso). Aspecto: limpo/usado de posto, na paleta da cena (não enferrujado). Câmera T-300: Fretes = balcão (mais perto, 8,6 m), Campanha = mesa (mesmo lugar). Qualidade: Baixa sem fumaça e sem luz da porta; Média com fumaça leve. Peso no APK 3,21 MB (teste < 4 MB). `-- --no-t323` = cena antiga (comparar). Licenças em `game/assets/LICENCAS.md` e `docs/CREDITOS_MENU_OBJETOS.md` (APROVADO) | Pedido do Marco (T-323). Prints `docs/capturas_t323/` (antes × depois), medidas `docs/capturas_t323/medidas.txt` |
| 2026-11-05 | **PROPOSTA (T-315, RESOLVIDA na T-323 acima): objetos de `docs/Referencias/Menu - Objetos` no fundo do menu.** Nada entrou no jogo. Recomendação: opção B (hangar, contêineres, prédio 49 reduzido, silos/chaminé, galpão com porta de enrolar no lugar da oficina e peças pequenas no balcão de fretes; ~3–4 MB no APK, +12–15 mil triângulos), em 2 etapas. Decisões do Marco: licença de cada pacote (`docs/CREDITOS_MENU_OBJETOS.md`, PENDENTE), opção A/B/C, linha `docs/Referencias/Menu - Objetos/` no `.gitignore`, manter o enferrujado ou repintar na paleta | Relatório `docs/ANALISE_MENU_OBJETOS_T315.md`, prints antes/depois em `docs/capturas_t315/` (protótipo fora do projeto). Regra de 2026-10-17: modelo de terceiros só entra com licença confirmada |
| 2026-11-05 | **Mapa da estrada na tela de Campanha (T-304) — A CONFERIR PELO MARCO.** Respostas do Marco: o Rival1 é só do chefe; a tela de Campanha antes da corrida fica. A tela ganhou: à esquerda, a carinha do chefe (placa do menu, sempre visível); no meio, o **mapa de Kanto desenhado em 2D** (`ui/components/road_map.gd`, só `_draw`, sem 3D): mar e costa simplificados das baías de Sagami e de Tóquio e da península de Izu, o Fuji, as cidades de cada trecho e os 3 trechos como estradas (vencido = dourado com ✓, atual = neon rosa com luz correndo, aberto = creme, fechado por Fama = cinza tracejado com cadeado), o alfinete VOCÊ no início do trecho atual (ao lado do chefe quando tudo foi vencido) e a carinha do chefe no fim da estrada dele (Kofu); à direita, "Campanha: x de 3 trechos vencidos", a placa pequena do rival do trecho (quando não é o chefe), próximo trecho, recorde, provocação e CORRER. **Mudança de regra da tela**: o trecho mostrado é o primeiro ainda não vencido, mesmo que falte Fama — antes, com o trecho do chefe fechado por Fama, a tela dizia "todos concluídos" por engano; agora diz "Este trecho abre com Fama 60 (você tem 35)" e o botão vira FRETES. Recusa do rival e tudo vencido continuam como antes. Protocolo continua 30. | Pedido do Marco (T-304). Prints de 6 casos em `docs/capturas_t304/` |
| 2026-11-05 | **Menu principal refeito (T-300, etapa B) — A CONFERIR PELO MARCO.** (1) **Faixas pintadas** no lugar da lista de botões: cada item é uma faixa feita no jogo por shader (noren de pano com vareta e fendas, placa de oficina de madeira laqueada ou aço com parafusos, andon de papel aceso), com padrão japonês próprio (seigaiha, asanoha, kumo, sakura, kikko; `JpPattern`), rótulo em pt-BR e kanji dourado em pincel (Yuji Syuku OFL, recorte de 58 KB só com os kanji do menu): CAMPANHA 全国制覇 (= o antigo Continuar), FRETES 運送 (mercado), GARAGEM 車庫, MULTIPLAYER 対戦, CORRIDA RÁPIDA 即走 e, menores, CONFIGURAÇÕES 環境設定, DIÁRIO 運転日誌 (tela nova "Diário de direção": recordes por trecho lidos do perfil + o NOVA CARREIRA, que saiu da lista principal) e SAIR 退出. Atrás da coluna, painel de biombo: seigaiha azul-escuro, faixas vinho com kumo/asanoha e filetes dourados. (2) **Cena viva** (`MenuBgTruckStop`, fundo padrão "a"; o posto da T-138 fica como `--menu-bg=a_old`): pátio de posto à noite com chuva fina, o caminhão REAL do jogador em marcha lenta (carroceria tremendo de leve, pisca-alerta, fumaça do escapamento — sai do topo dos escapamentos se houver —, motor baixinho), poças com reflexo de neon (abaixo do Ultra e no celular é reflexo falso por shader; no Ultra o SSR de verdade), vapor, mariposas nos postes, letreiros que piscam, carros na via expressa elevada, trem passando a cada 22–38 s, luzes de aviação. Câmera com respiração e parallax leve (mouse no PC; inclinação ou arrasto no celular). (3) **Interação**: focar/passar o mouse acende a faixa, ela dá um pulo, toca um estalo de relé (sintetizado por `tools/synth_menu_audio.py`, 0 créditos) e a câmera vai em movimento de grua ao lugar dela: Campanha = mesa com o mapa das rotas no terraço da loja, Fretes = balcão 運送受付 com paletes, Garagem = oficina 整備工場 (a porta de enrolar abre), Multiplayer = pátio com 2 rivais parados (1 no celular), Corrida rápida = frente do caminhão com faróis acesos, Configurações/Diário = cabine, Sair = plano aberto. Confirmar = taiko (o `vs_taiko_hit` que já existia) + 0,3 s de animação. O primeiro foco ao abrir não mexe a câmera; 9 s sem mexer, a câmera volta ao caminhão. **Buzina**: tocar/clicar no caminhão, tecla H ou botão X do controle (a buzina escolhida na oficina); acende os faróis por 6 s. (4) **Placas**: dinheiro 所持金 e fama 名声 em plaquinhas de madeira laqueada, o código do jogador como placa de registro japonesa (branca, letras verdes); o progresso vira mensagens do **rádio CB** do caminhão (campanha x/y, próximo frete, cargas no balcão, dica da buzina). (5) **Qualidade**: tudo por `Settings.quality`: Baixa sem chuva/insetos/rival/trem; Média (celular) 140 gotas, 10 insetos por poste, 1 rival, reflexo falso; Ultra (PC) SSR, névoa volumétrica, bloom, 2 rivais, 650 gotas. Perfil e rede **não mudam** (protocolo continua 30). | Pedido do Marco (T-300: "o menu parece gerado por IA"). Medido no PC (`docs/capturas_t300/medidas.txt`): Ultra 1920x1080 80 FPS médio (pior segundo 64); Média 327; simulação do celular (Compatibility, Média, 2400x1080) 356 FPS na GPU do PC e 318 chamadas de desenho — celular NÃO medido (nenhum aparelho conectado) |
| 2026-11-05 | **Nome do jogo: "Chrome Dynasty: Truck Dekotora" (T-300, etapa A). "Kaidō Bakusō — Chrome Legends" foi só o NOME DE TRABALHO** (decisão de 2026-10-15, abaixo). Logo: CHROME DYNASTY grande em letras cromadas com brilho que passeia, TRUCK DEKOTORA menor em dourado e o kanji 爆走 em neon como selo (`ui/components/chrome_logo.gd` + `neon_seal.gd`, feito no jogo por shader, sem imagem). Trocado no que o jogador vê: título da janela (`config/name`), nome do .exe (`product_name`), rótulo do app Android **"Chrome Dynasty"** (o nome inteiro não cabe embaixo do ícone), splash novo (`assets/ui/splash.png`, gerado por `scenes/tools/make_splash_t300.tscn`), canto da tela de carregamento (SceneFader), i18n (`game.title`/`game.subtitle`/`game.full_name`), arte da loja, relatório de desempenho, créditos dos murais, README/GDD/LOJA/política/teste com amigos/servidor e skills. **NÃO mudam (identificadores internos)**: pasta e repositório `dekotora-legends`, package id `com.marco.kaidobakuso`, nome do serviço/regra de firewall do servidor (`kaido-server`, "Kaido Bakuso servidor"), nomes das vozes no ElevenLabs e **a pasta de dados** (`user://` continua em `.../app_userdata/Kaido Bakuso` por `config/use_custom_user_dir` + `custom_user_dir_name`: sem isso o Godot criaria uma pasta nova e o perfil, as opções e o cache de shaders do Marco "sumiriam"). | Pedido do Marco (T-300). Conferido: `OS.get_user_data_dir()` antes e depois = a mesma pasta no PC; no Android a pasta é a do pacote (não depende do nome); no servidor Linux fica `~/.local/share/godot/app_userdata/Kaido Bakuso` como antes |
| 2026-10-26 | **Som do motor (T-220, pedido do Marco, item 16) — ANÁLISE + SINTETIZADOR NOVO PARA O MARCO OUVIR; padrão do jogo NÃO mudou.** Medido com numpy: os loops do ElevenLabs estão todos errados (a fundamental ouvida fica em 27–77 Hz em qualquer giro; a 2300 rpm deveria ser 116 Hz). Os loops sintetizados da T-197 (som atual) têm a fundamental certa, mas são "limpos demais" (toda explosão igual: periodicidade 0,71) e 57% da energia fica abaixo de 300 Hz, que o alto-falante do celular não toca. Novo: diesel procedural (`DieselSynth` + `EngineSynthVoice`, AudioStreamGenerator; ressonâncias do escapamento no barramento `EngineSynth`, em C++), tom contínuo, explosões diferentes entre si; modos `loops` / `synth` / `mix` em Opções > Áudio > Som do motor e em `game/data/audio/engine_audio.tres`; só o 6 cil. padrão (`voice_i6.tres`) até o Marco aprovar. Custo: 0,15 ms por quadro no PC, versão leve 0,09 ms (celular não medido). | Pedido do Marco (T-220). Detalhes na seção "T-220" no fim |
| 2026-10-26 | **Peso do caminhão (T-219, pedido do Marco, item 15) — PROPOSTA, números num arquivo só (`game/data/feel/truck_feel.tres`).** Simulação: arrancada e trocas de marcha mais lentas, troca de faixa com mais inércia e "arrasto" no fim, carga acima de 4 t (×1,25) e peças (×1,5) pesam a mais na inércia; padrão 0–100 km/h 22,6 → 23,7 s, troca de faixa 1,00 → 1,13 s (baú cheio 1,17 → 1,67 s). Visual: baú inclina para fora com mola (atraso e volta), cabeceio, suspensão nas baixadas e emendas do viaduto, câmera com mais atraso e FOV com teto, congelamento de 75 ms nas batidas (online só a câmera), fumaça de pneu/poeira, pancada grave, rangido, vibração da carroceria, vento; opções "Vibração do celular" e "Reduzir tremor da câmera". Bot que ficava preso atrás de um lento corrigido. Protocolo 15. | Pedido do Marco (T-219). Detalhes na seção "T-219" no fim |
| 2026-10-23 | **Pedágio de verdade, com física (T-207, pedido do Marco) — visual A CONFIRMAR PELO MARCO.** No km 0,15 de toda rota a pista se divide em **duas passagens** em volta de uma **ilha central** (a faixa do meio inteira, ±1,8 m, de 132 a 164 m) com a cabine; o acostamento acaba num **funil** de barreiras (60 m) e cada passagem tem 3,8 m (faixas 1 e 3 sempre cabem). **Bater no nariz da ilha = batida de frente como num veículo parado** (mesma regra/massa dos obstáculos da T-139: dano, carga, para a 6 m/s e sai para a passagem do lado, x = 0 vai para a esquerda); de lado = empurrado para fora (batida lateral ou raspada); encostar = raspada; acostamento = raspa e entra na passagem. Bots, rival e trânsito saem da faixa do meio antes (mesmas consultas de faixa fechada), o bot preso ao lado de alguém cai para trás dele para entrar ("zíper"), troca de faixa para a ilha é recusada perto dela. **Sem limite de velocidade nem parada** (é corrida: o ETC real pede 20 km/h). Passagem da esquerda **ETC/一般** (verde), da direita **ETC専用** (roxa); saiu o 止まれ/pare do acostamento. Duelo (largada nas faixas 1 e 3): custo 0 s; corrida rápida (jogador larga no meio, entre 2 bots): o último a passar perde ~4 s. Protocolo 10. | Pedido do Marco (T-207). Detalhes na seção "T-207" no fim |
| 2026-10-23 | **Abertura do duelo mais lenta e abrindo na hora (T-208, relato do Marco: "demorou para abrir e foi rápido demais").** Cena de **8,9 s + 3 s de contagem = 11,9 s** (antes 5 + 3): entrada 2,6 s (param em 2,1 s e respiram), guardiões 1,3 s, 対決 sozinho 1,2 s, **fase nova "faixas" 1,9 s** (faixas dos pilotos paradas ~2,5 s para ler), raio 0,9 s, arrancada 1,0 s. O relógio da cena começa no **1º quadro liso**: antes dele um preparo com tela preta + neblina roxa aquece os shaders (pista uma vez, estúdio com tudo aceso uma vez). O menu lê a corrida em segundo plano e a troca de tela mostra preto + neblina desde o clique. **Online: o servidor só começa a contar quando todos montaram a corrida** (`c_race_loaded`, no máximo 30 s) e avisa todos no mesmo instante (`s_state(COUNTDOWN)`); protocolo 11. | Relato do Marco no celular (T-208). Medidas em `docs/capturas_t208/medidas.txt`; detalhes na seção "T-208" no fim |
| 2026-10-23 | **Abertura do duelo refeita (T-204, pedido do Marco) — visual A CONFIRMAR PELO MARCO.** Estúdio preto com neblina roxa rasteira (volumétrica só no PC Ultra; no celular, planos de névoa baratos); os 2 caminhões DE VERDADE entram pelos lados em ângulo e param lado a lado de frente para a câmera, faróis e neon acesos; atrás deles sobem os guardiões **Raijin** (atrás do jogador, à esquerda) e **Fujin** (atrás do rival, à direita), arte NOSSA desenhada por código, cada um numa aura de chamas; **対決** entra com o taiko; as faixas dos dois pilotos aparecem juntas embaixo (sem a fala de provocação: não dá tempo de ler); um **raio** cai entre os dois com **UM clarão de 0,15 s** e trovão (opção nova **"Reduzir clarões"** troca por um brilho violeta suave e também suaviza o clarão da saída do túnel); corte: os dois arrancam para a câmera; na pista a contagem começa com eles já lado a lado no grid. **8 s no total (5 s de cena + 3 s de contagem)**, antes 9,4 s. Protocolo de rede 9. Saíram: área de descanso/praça de pedágio, detalhes de para-choque/viseira/mural, banner VS e o pisca-pisca de farol de provocação. | Pedido do Marco (T-204). Detalhes na seção "T-204" no fim |
| 2026-10-21 | **Cenário novo em UM trecho-piloto por rota (T-188, etapa 1) — AGUARDA APROVAÇÃO DO MARCO pelos prints.** Litoral 0,6–1,6 km, cidade 1,3–2,05 km, montanha 1,1–2,05 km (`ScenicZone`, `--t188=off|segment|all`, padrão `segment`): terreno com relevo e textura (grama em 3 tons, terra, rocha, copa de floresta, areia na costa, margem do outro lado da baía), montanhas em 3 camadas (morros perto, cordilheira do meio por código, maciços do horizonte com textura, normais suaves e perspectiva aérea), floresta nas encostas, quarteirões com calçada/ruas/telhados variados/8 fachadas/letreiros de neon com kanji (recuo ≥ 40 m do eixo), casas nos morros do litoral, pedras novas, placas do pórtico com texto na textura. **Global** (não dá para cortar por km): céu novo (estrelas pequenas, lua, nuvens com volume), luar azulado + brilho da cidade no horizonte à noite, neblina com a cor do horizonte; neve dos maciços do litoral/cidade 0,8 → 0,5 (para aparecer floresta). Texturas feitas por código (numpy/Blender e Noto Sans JP, OFL); nada baixado | Pedido do Marco (T-188). Custo medido no PC (modo médio): chamadas −1 a +10, triângulos +5%, textura +1,4 MB, FPS no ruído. Detalhes na seção "T-188" no fim |
| 2026-10-21 | **Biblioteca de cenário inteira no jogo (T-186) — escolhas visuais A CONFIRMAR PELO MARCO.** Inventário completo de docs/Modelos em `docs/BIBLIOTECA_CENARIO.md`. Lá só existe UMA espécie de árvore (Gleditsia, 6 variações), UM poste de luz (dentro da Ponte A) e UM personagem (o boneco do pacote ROAD SIGNS): as 6 Gleditsias, o poste da Ponte A (`lamp_bridge`) e o boneco (`person`) entraram; coqueiros (3 formas), cedro, pinheiro, árvore redonda e arbusto são **por código**. Árvores em **bosques por bioma** (nunca em fila), 2 LODs, MultiMesh; poste antigo na praça do pedágio e no litoral, poste da ponte no viaduto, na serra e nas pontes; pessoas no pedágio, no viaduto por cima e na abertura do duelo; **retrato** do motorista (busto com a camisa na cor do caminhão) na faixa do duelo, para o jogador e o rival. Só visual. Canter (`canter.obj`) continua fora (extraído de outro jogo) | Pedido do Marco (T-186). Detalhes na seção "T-186" no fim |
| 2026-10-21 | **Modelos novos e antigos de docs/Modelos aplicados (T-169, com T-163 e T-164).** Licença não é mais restrição (Marco). Entraram: **montanhas nevadas** no horizonte das 3 rotas no lugar dos cones (4 maciços do "Fundo Montanha Gelo", ~900 triângulos cada; neve cheia na montanha, só nos picos no litoral e na cidade; 16/10/6 maciços), **ondas do mar** (mapa de normais do pacote "Agua"), **árvore de folhas** (Gleditsia, 279 triângulos, 6,5 m: no lugar da árvore redonda na cidade, 25% na montanha, 20% no litoral do lado da terra), **poste** (coluna, caixa e suporte do poste novo no poste de energia da T-163), **pilar em T, guard-rail em W, postes com fios** (T-163), **viaduto rodoviário cruzando por cima** (cidade 2.050 m, montanha 2.580 m, seção da Ponte A) e **semáforos de faixa nos túneis** (seta verde / X vermelho ligados aos eventos, T-164). Tudo só visual; `--no-backdrop`, `--no-pontes-kit`, `--no-overpass`, `--no-poles`, `--no-lane-signals` desligam. Escolhas de lugar e quantidade feitas pelo Claude: **confirmar** | Pedido do Marco (T-169) e decisões da T-159. Detalhes na seção "T-169" no fim |
| 2026-10-21 | **Variedade de som do motor e buzinas (T-173) — números e sons A CONFIRMAR PELO MARCO.** (1) **O escapamento define o som do motor**: `exh_straight` (reto esportivo, rouco) = perfil `exh_rasp`; **novos** `exh_stack` (chaminés verticais, grave potente) = `exh_stack` e `exh_chrome_cut` (cromado cortado, estalos) = `exh_pop`; o escape padrão continua com os loops do próprio motor (`i6_std`/`i6_tuned`/`v8`). Cada perfil tem 3 loops (lenta, média, alta) que **substituem** os do motor; o motor só muda o tom (V8 ×0,9, 6 cil. preparado ×1,06). (2) **Turbina**: com turbo simples ou duplo toca o assobio do perfil (duplo 10% mais agudo e +2 dB) e o "pssh" do perfil ao soltar; no escape padrão, os sons de turbo antigos. (3) **Escapes novos na loja** (propostas, ver BALANCEAMENTO): chaminés +2% torque, +16 destaque, 28.000 ¥; cromado cortado +2,5%, +12, 22.000 ¥. As chaminés são só o som/estatística: **não montam** a peça visual `kw_exhaust_stacks` (ligar as duas é decisão pendente). (4) **Buzina escolhida na garagem** (aba MECÂNICA, seção BUZINA, **grátis**): automática (a da peça, como antes) ou uma das 6 (3 antigas + 3 novas: grave de navio, dupla de dois tons, musical dekotora). Vai no descritor de rede (`horn`, **protocolo 7**). (5) **Rivais offline**: motor/turbo/escape/buzina **sorteados só no som** (semente = rota + lugar no grid); a simulação deles não muda. Online: cada um ouve o motor e a buzina do descritor do outro (antes todos ouviam o 6 cilindros padrão). (6) A buzina de ar básica só sustenta ~0,3 s: o loop de "segurar" agora usa a janela medida de cada buzina (antes repetia silêncio). | Pedido do Marco ("3 de cada para validar"). 18 sons gerados no ElevenLabs, 627 créditos |
| 2026-10-20 | **Respostas do Marco sobre a T-159 (docs/Modelos/Road_pontes):** (1) todos os modelos que o Marco fornece são "Royalty Free (no AI)", sem exigência de crédito — vale também para os próximos; (2) o "Outdor" era mesmo um pórtico de placas; não será usado (os pórticos da T-146 ficam); (3) **sim** aos postes de energia com fios; (4) **sim** ao viaduto rodoviário cruzando por cima da pista; (5) **sim** ao semáforo de faixa no túnel (seta verde / X vermelho) ligado aos eventos de faixa fechada. Os modelos também servem de **referência para fases novas**: cada fase não precisa ter todos os itens; o coordenador mantém um catálogo de peças selecionadas para distribuir depois (docs/BIBLIOTECA_CENARIO.md) | Marco, 2026-10-20 |
| 2026-10-20 | **Campanha sempre 1 contra 1; amigos 2 a 4 com "comboio" (T-156, G1) — DECISÃO DO MARCO.** A corrida da campanha (Continuar, Mercado de fretes) é só o jogador contra o rival da rota (antes: + 2 bots). A **corrida rápida** (sem rota) continua com o jogador + 3 bots (o Marco não citou; **confirmar**). Online continua 2 a 4 jogadores (bots completam se a sala quiser); com **3 ou 4 jogadores é o modo "comboio": trânsito um nível mais leve** que a regra da sala (normal → leve, pesado → normal), aplicado pelo servidor e mandado no setup. | Pedido do Marco (G1). Detalhes na seção "T-156" no fim |
| 2026-10-20 | **Abertura "frente a frente" antes da largada (T-156) — visual e números A CONFIRMAR PELO MARCO.** Só apresentação (a simulação espera na largada e começa no fim da contagem, como antes). **Cheia (~9,4 s: 6,4 s de cena + 3 s de contagem)**: os dois caminhões de verdade (peças, pintura, adesivos, padrão de luz) estacionados de frente num cenário montado com peças que já existem — **área de descanso** (noite e fim de tarde: loja, máquinas de bebida, postes de sódio, neon) ou **praça de pedágio** (dia: 2 pedágios da pista, cabines, placas ETC/一般, pinheiros); faróis piscando de provocação; câmera nos detalhes (para-choque, viseira + andon, mural) com a **faixa** de cada um (brasão, nome do motorista e do caminhão, destaque das peças, fala curta); banner **VS** com mancha de tinta vermelha, 対決 e tambor; na pista, o **alinhamento** (os dois entram na faixa, câmera alta descendo) e a contagem com o corte lateral de sempre. **Curta (3 s)**: revanche (mesma rota e rival de novo, até fechar o jogo), corrida rápida e online com 3–4. Um toque/tecla/botão pula para a contagem. **Grid lado a lado** (StartGrid): duelo com uma faixa livre entre os dois (jogador na direita, rival na esquerda), 3–4 = três lado a lado + um atrás; a largada passou para 30 m da pista (atrás do zero não existe asfalto e a câmera ficava em cima do baú). **Rival da IA**: sem duelo nos 8 s iniciais, não prende o jogador no acostamento e não anda abaixo de 80% do ritmo só para ficar ao lado. Sem retratos (não existem): brasão com um kanji na cor do caminhão. **Online**: protocolo 6 (`intro`, `countdown_total` no setup; o servidor espera a abertura inteira) | Pedido do Marco (G1, inspirado no Art Truck Battle sem copiar). Detalhes, custo e medidas na seção "T-156" no fim |
| 2026-10-19 | **Acabamento visual F4 (T-155) — força do mural A CONFIRMAR PELO MARCO.** (1) **Mural aceso à noite sem luz real**: emissão no material do mural (baú e tampas da graneleira) com a própria arte, 1,0 perto da saia de LED, 0,78 no topo e 0,62 no meio, tingida de branco quente (e da cor do rival); força por hora do dia em `TimeOfDay.mural_glow` (noite 0,8, fim de tarde 0,4, dia 0) e 0,75 dentro de túnel de dia; garagem e menu ficam como estavam (têm luz de estúdio). A emissão fica sempre ligada no material (só a força muda) para não recompilar shader no meio da corrida. A **lona preta** da graneleira continua escura (lona real; só as tampas acendem). (2) **Ficha técnica compacta**: rótulo e valor na mesma linha para caber inteira em 540 de altura (16:9 e 20:9), "FICHA TÉCNICA" ao lado do nome, botão PERSONALIZAR visível; o aviso "potência e tanque não existem" virou **dica do título** (não cabia sem cortar). (3) **Carro batido**: rodas redondas nossas (20 lados, a da frente esterçada 9°) no lugar do pneu esculpido; lascas abaixo de 0,34 m cortadas (fora das rodas). (4) **Túneis**: muros listrados da boca viram 4 peças de 1,3 a 2,3 m de altura, 0,66 m de largura, com a face 0,15 m na frente da mureta; túnel antigo um pouco mais claro (concreto 0,42 + 0,78 × lâmpada), lâmpadas 0,2 × 0,3 × 1,3 m e poças de luz fracas (alfa 0,42) no asfalto. Corrigida regressão da T-153 no perfil do arco (bocas fechadas, chapa inclinada dentro dos túneis). | Pedido do Marco (F4, pendências vistas nas imagens). Custo medido (modo médio, sem vsync, `tools/measure_t155.sh`, 5 pontos): chamadas +0 a +3, triângulos +0,4 mil, textura +0,3 MB, FPS no ruído (184–196 → 190–238) |
| 2026-10-19 | **Trechos com 2 faixas de verdade (T-153) — posições e detalhes A CONFIRMAR PELO MARCO.** (1) São **parte da pista** (`RouteDef.lane_sections {start, end, lanes: 2, taper, look}`), não evento: valem com `--no-events` e com a regra de sala `events: false`, não esticam o prazo e o servidor manda a lista no setup (`lane_sections`, **protocolo 5**). Na simulação viram `TrackEvents.Kind.SECTION`, então jogador, bots, trânsito, recusa de troca e predição usam as mesmas regras de faixa fechada da T-139. (2) **Acaba a faixa da DIREITA** (a de ultrapassagem no Japão); a mureta da direita entra de 13 m para 3,0 m e a da esquerda de 13 m para 7,8 m, com transição suave; a linha de borda corre na frente da mureta e o meio fica zebrado. Quem insiste raspa na mureta (perde carga) e é obrigado a entrar na fila. (3) **Onde**: litoral = **ponte** sobre o mar em 2.440–2.745 m (trecho 2.400–2.760; a rota ganhou uma lombada de 3% em 2.400–2.800 m para a ponte ficar ~10 m acima da água); viaduto = **viaduto antigo** 2.270–2.510 m (logo depois do acidente fixo); montanha = **túnel antigo de 2 faixas** "湯坂隧道" (nome fictício) em 805–1.040 m, nas curvas do começo (trecho 780–1.060; túnel novo, o de 2.080 m continua largo). As posições evitam a janela onde o evento sorteado cai (senão o litoral e a montanha ficariam sem evento extra). (4) Eventos sorteados ficam a 120 m ou mais da zona do trecho (antes: 400 m de aviso + 200 m entre eventos), e placas de evento não ficam dentro do trecho. (5) Placas japonesas fictícias (atlas dos eventos ganhou 2 artes): painel de LED "この先 2車線 / 追越車線 終わり" a 600 m, losango 車線減少 a 400/200 m, placa azul "この先 2車線"; HUD "PISTA COM 2 FAIXAS". | Pedido do Marco (F2). Custo: chamadas de desenho iguais (±5), FPS no ruído (modo médio, sem vsync, 200–250); bots +1 a +3 s por corrida (média) |
| 2026-10-19 | **Ferrovia ao lado da rodovia (T-154) — A CONFIRMAR PELO MARCO.** Não havia peças de ferrovia de terceiros no PC: via, catenária, muro, viaduto, bocas de túnel, locomotiva e vagões **feitos por código**; o **bonde Urbos** do Marco virou o "trem amarelo" (repintado, sem logotipos). Linha do lado da terra (esquerda) no litoral (0–2.150 m), na cidade (rota inteira, elevada) e na montanha (1.240 m–fim, com o túnel); viaduto de trem por cima da pista na cidade (1.500 m) e na montanha (240 m). Trem só visual, relógio próprio, 1º ~10 s depois da largada e depois a cada 22–40 s, mesmo sentido ou contrário (mão inglesa), sempre "marcado" para passar pelo jogador; no viaduto, um trem em cima da pista quando o jogador passa (1 vez por corrida). Detalhes na seção "T-154" no fim | Pedido do Marco (F3). Custo medido em `docs/STATUS.md` (T-154) |
| 2026-10-19 | **Respostas do Marco sobre a T-152:** (1) "pode ser assim": a batida forte continua custando ~10 s, sem redução automática de marcha (kickdown) por enquanto; (2) tranco só nas batidas com o trânsito, por enquanto — o Marco vai testar e avisar; (3) números ok (frente 25–40%, raspão 8–15%, ônibus ×1,35) | Marco, 2026-10-19 |
| 2026-10-19 | **Carroceria graneleira (T-145) — A CONFIRMAR PELO MARCO.** (1) **Tamanho único = baú médio** (8,2 m de carroceria no mesmo chassi, 2 eixos traseiros, 12 m na pista, cresce para a frente nas cabines curta/jac como os baús): é o tamanho típico de uma graneleira de caminhão "truck", reaproveita chassi/rodas/hitbox e não cria um 4º comprimento para balancear. (2) **Fica com a lona preta do modelo** (graneleira de grão roda enlonada; a lona serve para qualquer carga e não precisa de um visual de carga por contrato). (3) **Mural nas tampas**: o PNG trocável do mural repete 3 vezes nas tampas (0,7 m de altura), já que a carroceria aberta não tem parede alta; a peça "painel lateral" desce para as tampas. (4) Dekotora de carroceria aberta: **cabeceira "torii" (鳥居)** cromada atrás da cabine com o andon da frente e luzes, **armação traseira** com o andon de trás. (5) **Regra de carga**: baú fechado leva eletrônicos, alimentos refrigerados e louça (`needs = box`); **graneleira leva granel — grãos e brita (cargas novas, `needs = open`)**; madeira, aço e peças industriais vão nas duas (`any`). Bloqueio no Mercado: "PRECISA DE BAÚ" / "PRECISA DE GRANELEIRA" / "PESADA DEMAIS" (graneleira acima de 14 t). O 1º contrato de cada trecho sempre serve no modelo atual, e trocar de modelo na garagem sorteia um quadro novo se nenhum frete servir. (6) **Números**: 14 t de capacidade, 7.500 kg vazia (500 kg mais leve que o baú), resto igual ao baú médio; **sem preço** (os outros modelos também são grátis na garagem); bots da corrida offline usam baú leve, longo e graneleira | Pedido do Marco ("carroceria nova… continua lógico com os baús também lógico"). Modelo "Carroceria_Brasil_Graneleiro" (Royalty Free License (no AI), confirmado pelo Marco) reduzido 81 mil → 7,8 mil triângulos; o .glb inteiro tem 66–78 mil (base_chata 77 mil). Medido no modo médio (litoral à noite): 75 FPS igual ao baú médio, chamadas ~385 vs ~405, textura 46 vs 50 MB |
| 2026-10-18 | **Baú premium no baú médio (T-136, piloto C3):** o baú `base` das 4 cabines passa a ser a versão LEVE de um modelo ALTO feito no Blender (chapa ondulada de verdade, trilhos, montantes, colunas, portas com ferragens reais) com os detalhes finos (rebites, juntas, vincos, borracha, desgaste, lascas, poeira) GRAVADOS em mapas: um atlas 1024² compartilhado (`tex_box_albedo/orm/nrm.png`, ORM = oclusão/rugosidade/metálico) + normais/oclusão do mural (1024×256); o mural continua PNG trocável. Texturas de base CC0 (Poly Haven Blue Metal Plate, ambientCG Metal012/Rubber004, 512 px em `blender/cc0/`). `--box auto` = premium só no `base`; leve, longo, Canter e carreta seguem com o baú antigo até o Marco aprovar. Escolhas técnicas sem o Marco: alumínio com metálico 0,55 (100% fica preto no Compatibility), 45% da oclusão também na cor, texturas do baú com compressão de VRAM e mipmaps, peças de poucos cm sem chanfro | Pedido C3 do Marco (detalhe nível premium dentro do orçamento de celular). Medido (viaduto à noite, modo médio, sem vsync): chamadas 302→304, triângulos por quadro +~2,7 mil, memória de textura 40,9→44,1 MB, FPS igual (~230–280, ruído); .glb do baú médio +4,5 mil triângulos (chata 72,6→77,1 mil) e +0,3 MB; pacote ~+5 MB (4,7 MB de textura comprimida) |
| 2026-10-18 | **Curva com controle por faixas (T-132): o caminhão SEGUE A FAIXA sozinho.** Até +30% da velocidade segura da curva o pneu raspa: custa velocidade (atrito forte perto do limite), o pneu canta e ele desliza no máximo 0,5 m para fora. Acima de +30% perde a faixa de verdade (o controle de faixa perde a força, a curva joga para fora e o pneu deslizando freia menos); o aviso "CURVA! ALIVIE" (HUD + vibração) aparece ~2 s antes, "DERRAPANDO!" ao escapar. O corpo só gira na troca de faixa (no máximo 3°, suave, em torno do eixo traseiro); na curva acompanha a pista (direção = eixo traseiro → dianteiro). A mesma regra vale para bots, servidor, predição do cliente e trânsito | Pedido do Marco (C2), com a medição dele: desvio de até 9,9 m e corpo torto > 2° em até 53% do tempo acelerando sem tocar. Depois: < 0,4 m e < 0,2° nas 3 rotas (`tests/test_lane_following.gd`). Números em `BALANCEAMENTO.md` |
| 2026-10-18 | **Peça de roda acompanha o pneu (T-133).** Calota/roda da loja escolhida vale para TODAS as rodas externas (frente, cada eixo traseiro, a de fora do rodado duplo; esquerda espelhada) e é filha do nó do pneu, então gira e estérça com ele; os pontos `MOUNT_WHEEL_*_FACE_*` viram só referência de encaixe. Cada roda gira por v / raio dela. Garagem: rodas giram devagar só na vista RODAS. Peças de roda sem sombra e escondidas além de 60 m (o pneu já tem aro cromado) | Pedido C1 do Marco. Feito em tempo de execução (`TruckWheels`), sem regerar .glb; com isso o custo ficou igual ao de antes (~+10 chamadas na corrida decorada) |
| 2026-10-18 | **Licença dos modelos: o Marco só baixa "Royalty Free License (no AI)" e confere antes; se algum exigir crédito, ele informa o autor.** Jipe Suzuki entra no tráfego (T-131). Prioridade nova: caminhão andando de lado (T-132) e rodas estáticas (T-133) | Pedido do Marco (T-130). Tunnel.obj e van.abc seguem fora até ele passar link/licença |
| 2026-10-18 | **Cabines só de modelos de arquivo (T-129).** Saem as 4 cabines feitas por código (padrão, clássica, aerodinâmica, teto alto; `truck3d/cab*.py` apagados). Ficam 4: **cara chata** (CF500, padrão dos perfis novos), **japonesa alta** (`jac`: JAC 1045 em escala 0,95 de altura e 0,88 de largura, teto 2,95 m e 2,5 m de largura como o baú, escapamentos atrás), **curta japonesa** (JAC 0,84, baú colado) e **americana** (Kenworth W990 só a cabine "dia" + capô + grade, sem dormitório, sem marcas; eixo dianteiro 0,46 m mais à frente). Perfis, perfis do servidor e descritores de rede com id antigo caem na nova mais parecida (`CabCatalog.LEGACY`: padrão/clássica/teto alto → chata, aerodinâmica → jac), sem mudar `rev`. A carreta guardada passa a usar a chata. Na interface os nomes não citam marcas ("Japonesa alta", "Americana"). | Pedido do Marco ("colocar a cabine JAC que tá nos arquivos e as outras e retirar as feitas por código"). Chata como padrão: é a cab-over japonesa grande com dormitório, a mais próxima do Dekotora clássico. A JAC grande foi escalada diferente da curta (mais alta e larga) para não ficar repetida. **Confirmar com o Marco:** nomes na garagem, padrão = chata, rivais sem a americana (bots: chata/jac/curta) |
| 2026-10-18 | **10 peças de personalização tiradas dos modelos de terceiros (T-126)**: Kenworth W990 (escapamentos altos, tanque, degraus, para-sol, para-choque, grade), Fumi SC (aerofólio de teto, rodas esportivas), JAC 1045 (rodas de aço, caixa de ferramentas); marcas e emblemas fora, materiais nossos, ≤ 3,6 mil triângulos cada. Dois encaixes novos (`exhaust_stacks`, `roof_wing`) e um ponto de montagem criado em tempo de execução (`MOUNT_STACK_R/L`, `TruckNode.add_extra_mounts`) para não regerar os 20 .glb do caminhão. Preços/destaque/Fama são proposta (Fama necessária pela regra do preço) | Pedido do Marco (todos Royalty Free). Medido na corrida (modo médio): 75 FPS antes e depois, +~10 mil triângulos e chamadas iguais (~350–400) |
| 2026-10-18 | **Trânsito com tipos de veículo (T-124):** carro, **ônibus** (13,3 m, lento, 12 t) e **esportivo** raro e rápido; tipo fixo pelo índice do veículo; quem alcança um mais lento troca de faixa ou segue atrás (ninguém atravessa ninguém); hitbox e massa por tipo. **6 modelos de terceiros no tráfego** (Van 01, Ascona, Falcon, SUV, Fumi SC, ônibus Jetset), reduzidos para 4,7–8,8 mil triângulos e **re-texturizados só com cores lisas** (atlas 4×4 próprio): nenhuma textura do autor vai para o jogo e o emblema da grade some; os 4 carros antigos continuam na mistura | Pedido do Marco (todos os modelos confirmados Royalty Free em 2026-10-18; os Sketchfab Standard entram pela mesma regra). Números de velocidade/massa/frequência são proposta (`BALANCEAMENTO.md`). Medido no modo médio: superfícies do trânsito 96 → 65, chamadas de desenho iguais ou menores, +~12% de triângulos, FPS igual |
| 2026-10-18 | **Caminhão base Canter e 6ª cabine "curta" (T-125), da malha do JAC 1045** (CGTrader, Royalty Free): Canter = cabine/chassi/motor/suspensão/tanque/lanternas do JAC em escala 0,74 (6,9 m, cabine 2,1 m) + baú NOSSO de 5 m (2,3 m de largura, teto a 3,0 m, mais alto e largo que a cabine), rodas nossas e decoração V7; só existe com a cabine dele (a escolha de cabine do perfil fica guardada para os outros baús). Cabine curta = cabine do JAC em escala 0,84 nos baús leve/médio/longo; como ela é ~1 m mais curta, **o baú cresce 1,22 m para a frente** (mesmo comprimento total) e os escapamentos verticais atrás da cabine saem. Pontos de montagem do Canter com **escala** (0,88 cabine/rodas, 0,92 baú): as peças do caminhão grande encolhem junto. **Balanceamento por modelo** (`BodyDef`, `data/bodies/*.tres`): Canter 3,5 t vazio, 4 t de carga, 7 m na pista (hitbox), agilidade 1,1, torque ×0,55; leve/médio/longo continuam com os números de antes (só a capacidade muda) | Pedido do Marco (T-120 virou T-125 com a malha). Valores do Canter são proposta para testar; dar números próprios ao leve/longo fica para o Marco decidir |
| 2026-10-18 | **Texturas do caminhão compartilhadas (T-118):** uma cópia só em `assets/vehicles/dekotora/textures/`, aplicada em runtime por `TruckTextures` (achada pelo nome `tex_*` da miniatura extraída do .glb); os .glb levam miniaturas 4×4 com a cor média como reserva. O mural continua embutido (já é trocado pelo TruckNode). Quem carregar um .glb do caminhão sem o TruckNode precisa chamar `TruckTextures.apply(no)` | Opção (b) aprovada pelo Marco na T-106. Medido: .pck 97,5 → 54 MB, memória de textura na corrida 53 → 43 MB, mesmas chamadas de desenho |
| 2026-10-18 | **Identidade visual: as três, uma por fase** (A noite de neon, B fim de tarde, C dia de verão). Tóquio = noite, Litoral = fim de tarde, Hakone = dia; fases futuras escolhem a hora no `.tres` da rota. Mais um caminhão base "Canter" (cabine pequena e baú um pouco maior que o dos nossos baús) e uma 5ª cabine "cara chata" (referência: International CF500) | Decisão do Marco (T-090 resolvida). Modelos de terceiros do CGTrader só entram com licença confirmada (`docs/NOVOS_MODELOS.md`): por enquanto cabine e Canter são refeitos por código usando os modelos só como referência de proporção |
| 2026-10-17 | **Modelos de terceiros: só entram no jogo com licença confirmada (link e tipo) e com marcas/logotipos apagados; os arquivos originais nunca vão para o Git** (`docs/Novos modelos/` está no .gitignore) | T-115. **Proposta (2026-10-18), baseada no texto de licença que o Marco colou. Rótulos informados por ele: Van 01 (foad3d) = Royalty Free; International CF500 (dany-sanchez) = Royalty Free (no AI); Canter do CGTrader = Royalty Free, mas é outro arquivo (1.296 polígonos), diferente do `canter.obj` da pasta, que continua descartado; carro Suzuki = rótulo ainda não informado; Mercedes 3131 = Editorial (fora):** só licença "Royalty Free" do CGTrader (nunca "Editorial" nem "Custom" sem ler as condições); modelo entra reduzido e re-texturizado, nunca como arquivo original; no export, as pastas desses modelos vão em `.pck` criptografado (a licença Royalty Free exige medida razoável contra extração dos arquivos 3D); autor entra em `game/assets/LICENCAS.md` como crédito (as páginas de download pedem "Give credit to ..."). |
| 2026-10-17 | **Cabine "realista" (T-106), nas 4 cabines:** casca com cantos verticais mais redondos, frente levemente curva vista de cima e **recorte de verdade do arco da roda** (antes era um arco preto pintado por cima). Vidros, faróis, grade e frisos agora **acompanham a curva da casca** (`truck3d/cab_surface.py`: coordenada q ao redor da frente). Porta com vinco contornando a roda, janela com borracha, maçaneta em concha, fechadura, pega-mão, dobradiças aparentes só na clássica; espelho com haste e espelho grande-angular; espelho de canto do lado do passageiro (costume japonês); para-brisa envolvente com limpadores estacionados e grelha da caixa de ar; degraus rebaixados atrás da roda; para-lama com aba, forro da caixa de roda e protetor de lama; para-choque envolvente por perfil varrido (pintado no padrão/aero/alta, cromado com borracha na clássica); defletor de teto por loft. A faixa rosa desceu para a linha de cintura (1,62 m) para não cobrir a maçaneta. Triângulos: +2,5 mil por modelo (~4%) | Pedido do Marco: "melhorar a cabine, as portas e tudo mais, ficar o mais realista". Referência Volvo FH (docs/dekotora_volvo_3d_references/) |
| 2026-10-17 | **Texturas do caminhão feitas por código (numpy, `lib/tex_truck.py`), sem baixar nada:** pintura com sujeira por altura (poeira/lama embaixo, escorridos de chuva, lascas de pedra redondas, riscos), rugosidade variável (verniz brilhante, sujeira fosca) e mapa de normais (ondulação da chapa + casca de laranja); plástico preto com poeira clara embaixo; para-brisa com película de poeira fora dos arcos dos limpadores; grade em colmeia; grelha de fendas; chapa xadrez com relevo; pneu com banda gasta mais clara e flanco com poeira. UV "por altura" (`mesh3d.uv_height`). **Sem flocos metálicos por pixel** (não aparecem a 30 m e o PNG não comprimiria). Texturas extraídas pelo Godot marcadas como compressão de GPU (VRAM) e mapas de normais como tal | Mesmo pedido ("textura melhor, feita por você"). Custo: ~1,2–1,5 MB de textura por .glb (antes 0,06 MB); cada .glb carrega a sua cópia (ver pendência de texturas compartilhadas no STATUS) |
| 2026-10-17 | **Controle SÓ por faixas, em todas as plataformas** (celular e PC): 3 faixas + acostamento; 1º toque liga a seta, 2º toque no mesmo lado em até ~1,5 s executa a troca (~0,7 s). Volante livre e inclinação do celular saem. Trocar para faixa ocupada vira empurrão/batida lateral (é assim que se "fecha" o rival; não existe botão de bater). Curva: o caminhão segue a faixa sozinho (só escapa se entrar rápido demais) | Lote ATB-1 (referência Art Truck Battle, `docs/REFERENCIA_ART_TRUCK_BATTLE.md`). Decisão do Marco |
| 2026-10-17 | **Prazo de entrega:** tempo restante desce desde a largada; acabou o tempo = derrota. **Vitória = chegar primeiro E dentro do prazo**; chegar depois do rival = derrota | Lote ATB-1 (itens #1 e #2). Decisão do Marco |
| 2026-10-17 | **Rivais recusam o desafio por falta de fama e de destaque**; **nota de "destaque" calculada pelas peças**; **loja em duas abas: Decoração e Mecânica** | Lote ATB-2 (a implementar depois do lote ATB-1 testado). Decisão do Marco |
| 2026-10-17 | **Primeira pessoa: descartada** (só câmera externa) | Decisão do Marco, confirma a recusa anotada na análise de referência |
| 2026-10-17 | **Decoração Dekotora no caminhão base** (todas as cabines e baús): fileiras de luzes de marcação (laterais, traseira, "sobrancelha" da cabine), andon na frente do teto (銀河丸, "Ginga-maru", nome provisório do caminhão) e na traseira (街道爆走, nome do jogo), mural geométrico (sol poente, Fuji, ondas seigaiha, raio dourado) que substitui as tábuas e a faixa rosa das laterais. O mural é um PNG trocável; rivais tingem o mural com a cor deles | V7 do plano visual. Figuras (dragão, carpa) ficam para arte feita por pessoa/IA de imagem: basta trocar `murals/mural_side.png` |
| 2026-10-17 | **Cromo por matcap** (`ChromeMatcap`, texturas `matcap_chrome_night/day.png` geradas por `build_matcaps.py`): o ambiente pintado é SOMADO ao cromo PBR (nunca fica mais escuro), modo pela hora do dia; vale para caminhão e acessórios (cromo e dourado). Garagem usa o modo noite | V6. Antes o cromo ficava quase invisível à noite (sem reflexo de tela no Compatibility); comparação em docs/direcao_arte/cromo_*.png e na ferramenta scenes/tools/chrome_compare.tscn |
| 2026-10-17 | **Texturas CC0 do Poly Haven** (asfalto Asphalt 02, concreto Concrete Wall 008, 1k, registradas em assets/LICENCAS.md); mureta e boca de túnel com chuva escorrida (`concrete_streaks.png`); asfalto com trilhas de roda escuras, remendos e recapeamento por trecho (cor por vértice, sem custo); sujeira dos caminhões mais forte embaixo. **Efeitos de velocidade com chave em Opções > Gráficos:** linhas nas bordas (>110 km/h), tremor (>100 km/h), FOV maior, atraso da câmera na curva, clarão no Passing, faíscas ao raspar a mureta, reflexo falso das luzes no asfalto molhado, rastro das lanternas e chuva (desligada por padrão) | V4/V5 do plano visual. Metal pintado/escovado não foi baixado: o cromo será resolvido pelo matcap (V6). Custo: modo médio ~335–350 chamadas (antes ~330) |
| 2026-10-17 | **Estrada de via expressa japonesa (só visual, a simulação não mudou):** sem zebra; faixa amarela contínua nas curvas fortes (|curva| ≥ 0,9); 速度落とせ e "80" pintados antes delas; delineadores e olhos de gato que brilham à noite; pórticos verdes com kanji + romaji a cada 650 m; **a rota da cidade virou viaduto** (tabuleiro a 9 m, pilares, barreiras de som em trechos alternados, só no modo médio/alto); **túneis por rota** (`RouteDef.tunnels`: Tóquio 980–1280 m, Hakone 2080–2380 m) com luz de sódio pintada e luz laranja piscando sobre o caminhão | V3 do plano visual. Custo medido: ~315–345 chamadas no modo médio (antes ~330) |
| 2026-10-17 | **Hora do dia por rota** (`TimeOfDay`, presets night/dusk/day em `data/time/`; campo `time_of_day` no RouteDef). Proposta inicial: Tóquio = noite (A), Litoral = fim de tarde (B), Hakone = dia de verão com Fuji (C); `night` da rota acompanha (música e faróis). Substitui o protótipo do patch 02. Sombra continua só no modo alto | V1/V2 do plano visual. Marco escolhe a identidade principal em docs/DIRECAO_ARTE.md; trocar a hora de uma rota é uma linha no .tres |
| 2026-10-17 | **Plano visual (docs/PLANO_VISUAL.md) adotado.** O ambiente noturno do patch 02 (ceu com estrelas e lua, sem zebra rosa, asfalto umido, pocas de luz de sodio) e PROTOTIPO: sera refeito pelo sistema de hora do dia (V2). Efeitos novos so como truques baratos (sem SSR/GI no Compatibility), cada um com chave de qualidade | Analise visual do Marco em docs/dekotora_analise_visual/ (cara de IA: tudo no mesmo tom, sem luz que conta historia) |
| 2026-10-16 | **Salto de qualidade visual: apresentação em 3D real (plano B) com modelos PBR (.glb)**, mantendo a simulação igual. O plano A (sprites pixel art, `scenes/race/race.tscn`) continua no repositório como alternativa | Marco: "quero muito mais qualidade nas imagens finais" + pediu biblioteca de acessórios 3D PBR para Godot. A simulação é separada do visual, então trocar a apresentação não refaz a lógica. Decisão inferida dos pedidos: Marco confirma ou volta ao plano A |
| 2026-10-16 | Suposições de pagamento (docs/GDD não define): 1 Fama = 50 ¥ de bônus; cada ultrapassagem = 2 Fama; vácuo = +20% tração e +2 m/s; barra de Passing enche 4%/s acima de 70% da velocidade máxima e gasta 35%/s | Preencher lacunas do GDD para poder testar; ajustar jogando |
| 2026-10-16 | P40 (peças) segue `docs/PROMPT_ACESSORIOS_3D.md`: biblioteca de 32 acessórios 3D modulares (.glb + .blend + catálogo) em vez das 16 peças só em sprite. **Os sprites 2D continuam saindo desses mesmos modelos** (render ortográfico do pipeline atual), então plano A e plano B usam a mesma arte | Pedido do Marco. O texto de BALANCEAMENTO (16 peças com preço/peso) fica como base de dados; os 32 acessórios novos precisam de linhas de balanceamento (Claude propõe, Marco aprova) |
| 2026-10-15 | Nome do jogo: **Kaidō Bakusō — Chrome Legends** (tela: "KAIDO BAKUSO"). Pasta/repositório continuam `dekotora-legends`; "Dekotora" continua como nome do gênero | Pedido do Marco: nome novo com homenagem discreta ao original. "Bakusō" (爆走) vem de *Bakusō Dekotora Densetsu*; "Kaidō" = estrada; "Legends" = Densetsu. Provisório até o Marco aprovar |
| 2026-10-15 | Perfis do servidor em JSON (um por jogador), não SQLite | O Godot não traz SQLite embutido; para poucos amigos JSON basta; addon godot-sqlite se crescer |
| 2026-10-15 | Skills do projeto: blender-pixelart (com pxlib testado no Blender 5.2), godot-dekotora (comandos testados no Godot 4.7.1), arte-dekotora | Menos tentativa e erro; armadilhas já descobertas ficam registradas |
| 2026-10-15 | Time de agentes: coordenador (Sonnet), ajudante-rapido (Haiku), especialista (Opus), supervisor (Sonnet), com quadro e log compartilhados | Usar o modelo certo para cada esforço e dar visão total ao Marco |
| 2026-10-15 | Arte toda feita no Blender por scripts Python do Claude, renderizada como pixel art | Sem créditos no PixelLab; modelos 3D garantem ângulos e peças consistentes; teste de como o Claude se sai |
| 2026-10-15 | Multiplayer online 2–4 jogadores, servidor dedicado autoritativo em Godot headless | Jogar contra os amigos, com batidas e dano iguais para todos |
| 2026-10-15 | PC Windows além de Android, com jogo cruzado; foco continua no Android | Amigos podem jogar de qualquer lugar |
| 2026-10-15 | Peças têm peso, durabilidade e Fama; dano por zona; reparo custa dinheiro | Equilíbrio entre caminhão pesado/resistente e leve/frágil |
| 2026-10-15 | Peças de motor: 3 motores, 3 turbos, escape, freio-motor; som em camadas no ElevenLabs | Variedade de desempenho e de som |
| 2026-10-15 | Projeto pessoal, sem prazo | Fazer bem feito e aprender |
| 2026-10-14 | Godot 4 em vez de Unity; estrada pseudo-3D como plano A | Mais leve, grátis, melhor para 2D no celular |

## 2026-10-16 — Mercado de fretes com contratos (etapa G da UI premium; Marco: "pode seguir e fazer todos")

- Contrato = trecho + origem/destino (cidades do trecho, campo `places` do RouteDef) + tipo de carga (`data/cargo/*.tres`) + peso + valor.
- Capacidade do baú: leve 6 t, médio 12 t, longo 16 t (`Contracts.CAPACITY_T`). Contrato mais pesado que o baú aparece como "BAÚ PEQUENO".
- Valor = frete do trecho × multiplicador da carga × (0,8 + 0,6 × peso relativo na faixa da carga), de 50 em 50.
- O peso da carga entra na massa do caminhão do jogador (mais pesado = mais lento); a fragilidade multiplica o dano na carga
  (eletrônicos 1,8; louça 2,2; aço 0,5). Bots e multiplayer continuam com a carga padrão (4 t).
- O quadro é sorteado com semente salva no perfil: muda ao concluir um frete e ao tocar ATUALIZAR (sem custo).
  "Continuar" pega o contrato de maior valor do próximo trecho que caiba no baú.
- Suposições a revisar com o Marco: pesos, multiplicadores e se ATUALIZAR deve custar algo.

## 2026-10-18 — Placas de veículo e sinalização japonesa (T-130; Marco: "coloquei modelos de placa e sinalização, verificar e aplicar")

- Inventário em `docs/INVENTARIO_MODELOS.md`: nenhum modelo trazia placa de trânsito ou letreiro aproveitável; as placas de carro
  que existiam eram **fotos de placas reais** (Austrália no Fumi, Nova York no Camry) e não foram usadas. `Downloads\Tunnel.obj` e
  `Downloads\van.abc` (licença desconhecida, caminhos de outro PC) ficaram **fora do projeto** até o Marco mandar o link/licença.
- Placas **fictícias** feitas por código: atlas de 64 placas (`PlateCatalog`, 4 estilos reais: branca particular, amarela kei, verde
  comercial, preta kei comercial), cidades reais de Kanto/Tokai com números inventados. Caminhões = placa verde comercial 40 x 20 cm;
  carros = 33 x 16,5 cm; ônibus = verde grande; carros pequenos (hatch, kei) = amarela (1 em 5 preta).
- Todas as placas da corrida num **MultiMesh único** (1 chamada de desenho); a sinalização inteira em **2 chamadas** (faces com atlas +
  postes/costas). Materiais **sem luz por pixel** (claridade pela hora do dia), para não pagar passada extra de farol no Compatibility.
- Sinalização à **esquerda** (mão inglesa), em cima da mureta: limite 80 (litoral), 60 (cidade e montanha), 60/50 antes das curvas fortes;
  losango amarelo de curva/túnel/queda de pedras, chevrons por fora das curvas fortes (|curva| ≥ 0,9), painéis de km a cada 1,3 km,
  出口 perto do fim, placa com nome e "延長 300m" na boca do túnel (nomes inventados: 臨海トンネル, 仙石原トンネル) e 止まれ pintado
  no **acostamento** do pedágio (as faixas da corrida seguem livres). Losango de aviso no padrão japonês (não triângulo).
- Gancho barato para a placa do jogador: `profile.plate_cell` (célula do atlas) e `TruckNode.plate_cell`; ainda sem tela para escolher.
- Suposições a revisar com o Marco: limites por rota, densidade de placas, "止まれ" no pedágio, nomes dos túneis.


## 2026-10-18 — Telas com acabamento final (T-138, E1)

- **Telas presas às bordas**: `window/stretch/aspect = "expand"` (antes "keep", que punha faixas pretas nas laterais em celular
  20:9). A base continua 960x540; numa tela 2400x1080 o jogo enxerga 1200x540 e o espaço a mais vai para os lados. Menu,
  garagem, lobby, opções, pausa e resultado agora são montados com containers (margem + colunas), sem posições fixas em pixels.
  HUD da corrida e botões de toque acompanham a largura (botões da direita presos na borda direita).
- **Fundo do menu em 2 opções** (`MenuBackdrop`): **A = posto de estrada à noite com neon (padrão)** e B = rodovia à noite.
  O Marco troca em Opções > Gráficos > "Fundo da tela inicial" (`Settings.menu_bg`, troca na hora). O galpão antigo fica só por
  argumento (`--menu-bg=hall`) para comparar. Escolha do padrão é provisória: o Marco decide olhando `docs/capturas_t138/`.
- **Garagem**: câmera mais perto (caminhão ~60% da largura), cromo **neutro de estúdio** (`matcap_chrome_studio.png`, cinza com
  softbox, sem o azul da noite) e luz de preenchimento branca quente (antes ciano). A prévia de dia usa o cromo "day".
- **Rodas na garagem**: ficam paradas até o jogador tocar **VER EM MOVIMENTO** (barra de vistas), tocar numa roda ou instalar
  uma roda/calota nova. Trocar de vista desliga o giro. (Antes giravam sozinhas só na vista RODAS, T-133.)
- **Resultado**: tela nova por containers, centralizada. Título por desfecho (**"1º LUGAR"**, **"DERROTA"**, **"TEMPO ESGOTADO"**)
  e frases simples (`ResultText`): por que ganhou/perdeu, quanto da carga estragou e por quê (batidas, encostadas, dano no baú),
  peças quebradas/amassadas e a Fama. Na derrota e no tempo esgotado diz que o frete não é pago. A simulação passou a contar
  `cargo_hits`/`cargo_touches` (só contadores, sem mudar a física).
- **Textos**: todos os textos fixos das telas viraram chaves em `pt-BR.json` (lobby, opções, garagem, motivos de bloqueio);
  `tests/test_i18n_keys.gd` garante que toda chave usada existe e não está vazia. Nomes dos rivais ganharam acento
  (Trovão Rosa, Dragão de Aço).
- **Capturas**: `bash tools/ui_shots.sh 960x540 PASTA` (todas as telas). Para 2400x1080 use `1200x540`: a janela não passa do
  tamanho do monitor e, com essa configuração de stretch, o layout é idêntico (só muda a nitidez).
  `docs/capturas_t138/antes_960x540` (commit dc7c539) e `depois_960x540` / `depois_1200x540`. Não há "antes" em 20:9: o jogo
  antigo desenhava sempre 960x540 e o resto da tela do celular ficava com faixas pretas nas laterais.
## 2026-10-18 — Eventos de pista (T-139, pedido do Marco "C4: acidente, obras, estreitamento 3 para 2 faixas")

- **Três tipos**, sempre fechando faixas **vizinhas** e **nunca as 3**: acidente (1 ou 2 faixas, inclusive só a do meio), obras
  (1 ou 2 faixas) e estreitamento (só uma faixa **de fora** acaba). Formato de dado: `{kind, z, length, lanes:[1..3]}`
  (`RouteDef.events`), z = início do afunilamento; `length` inclui o afunilamento.
- **Mesma geometria para tudo**: a área fechada em cada z é um intervalo em x (`TrackEvents.interval`), que cresce suave no
  afunilamento (acidente 45 m, obras 60 m, estreitamento 120 m + 80 m de reabertura). Simulação, bots, trânsito, visual e HUD
  leem o MESMO intervalo (os cones ficam exatamente onde o caminhão bate).
- **Regras físicas** (`sim/event_contact.gd`): cone = −0,7 m/s e toque na carga a cada 5 m dentro do afunilamento; veículo
  parado/barreira = batida de frente com a massa de um carro parado (1.500 kg, `DamageModel`), o caminhão não atravessa, cai
  para 6 m/s e passa a mirar a faixa aberta mais perto; fim de faixa (estreitamento) = parede que empurra para dentro, raspando
  (perde velocidade e carga) e obriga a entrar na faixa vizinha (quem está ao lado disputa a vez pela colisão normal).
  **Faixa aberta só encostando na beirada** (escorregada na curva, empurrão) apenas raspa (sem batida). Trocar de faixa para
  uma faixa que fecha logo à frente é **recusado** (a seta continua piscando, HUD mostra "FAIXA FECHADA").
- **Obras com limite de 60 km/h** (pedido "limite de velocidade"): a regra escolhida foi **chapas de aço na faixa ao lado da
  obra**: acima de 65 km/h, a cada 0,5 s a carga sacode (`cargo_hit` pelo excesso × 0,25; sem dano no caminhão). É uma
  escolha do jogador: passar devagar (perde ~5 s) ou passar rápido e perder prêmio (a 100 km/h, ~8% numa obra curta).
  Bots e trânsito respeitam o limite. **Confirmar com o Marco** (alternativas: multa fixa em ¥, ou limite só visual).
- **Determinismo e rede**: eventos fixos da rota + até `random_events` (1) sorteados com `random_chance` (45%) pela semente
  da corrida (`RouteDef.build_events`; sem sorteio nos 650 m iniciais, nos 350 m finais, em túneis e nas curvas mais
  fechadas; 200 m livres entre eventos). Online o **servidor sorteia** e manda a lista no `race_setup` (campo `events`,
  protocolo versão 2); a regra da sala `events: false` desliga. O dano dos eventos vai pela atualização de dano normal.
- **Prazo estica** com os eventos (o cliente do frete "sabe" do acidente): acidente de 1 faixa +3 s, obras +7 s,
  estreitamento +3 s, 2 faixas fechadas +8 s (média medida da perda dos bots difíceis, `tools_dev/measure_event_times.gd`).
  O HUD mostra "PRAZO +N s" quando o aviso aparece.
- **Eventos fixos por rota** (propostas): litoral = estreitamento da faixa da direita em 1.650 m; viaduto = acidente nas faixas
  do meio e da direita em 2.000 m; montanha = obras na faixa da direita em 2.450 m.
- **Visual** (`road3d/track_events_3d.gd` + `event_props.gd`, atlas `assets/textures/event_atlas.png` feito por
  `tools_dev/make_event_atlas.gd`): 3 chamadas de desenho por evento (malha única com cones/barreiras/caminhão de obra/
  pintura, faces com atlas, luzes piscando por shader) + 2 carros batidos do trânsito no acidente (+8). Placas do evento do
  lado **direito** (canteiro), por dentro da mureta, para não brigar com a sinalização da esquerda nem com a barreira de som.
- **Som**: usa o que existe (cone = batida leve, raspada = batida leve 2, chapa = batida leve, aviso = bip da contagem);
  nomes pedidos ao ElevenLabs em `docs/AUDIO_ELEVENLABS.md` (`cone_hit`, `barrier_scrape`, `steel_plate_clank`,
  `event_alert_chime`, `roadworks_loop`), que entram sozinhos quando o arquivo existir.
- Suposições a revisar com o Marco: frequência do sorteio (45%), posição dos eventos fixos, a regra das chapas, os valores de folga
  do prazo, textos do HUD e se o acidente deveria ter viatura de polícia.

## 2026-10-19 · T-143: viatura e carro batido no acidente, jipe no trânsito

- **Licença**: Camry (viatura), jipe Suzuki e o carro batido são "Royalty Free License (no AI)", confirmado pelo Marco
  (`game/assets/LICENCAS.md`). Os originais continuam fora do Git; só os `.glb` reduzidos entram.
- **Viatura** (`car_police.glb`, 7,3 mil triângulos, 4 chamadas): pintura **japonesa genérica** (metade de baixo preta, de
  cima branca, divisa reta logo abaixo das maçanetas) no lugar do NYPD; sem textos, brasão, números, emblemas Toyota, grade
  com logotipo, placas e interior. **Giroflex só vermelho** (padrão do Japão; as lentes azuis do original viraram
  vermelhas), esquerda e direita piscando alternadas por shader (`road3d/police_beacon.gd`) + 2 brilhos no lote de luzes
  do evento (sem chamada a mais). A viatura **não anda no trânsito**: só aparece parada no acidente.
- **Acidente**: a viatura fica primeiro (a que o motorista encontra), um pouco atravessada na faixa ao lado da pista
  livre; o carro batido (picape amassada, `car_wreck.glb`, 6 mil triângulos, 2 chamadas) fica ~7 m depois, virado para o
  outro lado, com pisca-alerta só atrás (a frente está amassada). Cor do batido: azul, vermelho ou cinza escuro
  (contrasta com o preto/branco). Antes eram 2 carros comuns do trânsito.
- **Jipe** (`car_jeep.glb`, 5,1 mil triângulos, pintura trocável, letras "SUZUKI" apagadas) entrou no tipo CARRO do
  trânsito (9 modelos agora); comprimento 4,0 m para caber no hitbox de 4,5 m do tipo.
- **Carro batido sem materiais**: o arquivo só tem geometria (sem UV nem cores); a malha é refeita em voxels de 3 cm e
  alisada antes da redução (a original virava espinhos), e as cores saem da posição (rodas, interior, lanternas, fundo).
- Custo medido (viaduto à noite, modo médio, `--fps-log --quality=1`, parado no acidente): superfícies do evento 11 → 9,
  chamadas de desenho iguais (357/335/352 → 358/330/354), textura +0,4 MB, vídeo +1 MB, FPS igual (~74, limitado pelo monitor).
- Depuração nova: `--traffic-model=car_jeep` (todo carro comum do trânsito vira esse modelo, para capturas).

## 2026-10-19 — T-141 + T-144: força das batidas, arremesso do trânsito, freada forte e buzina

- **Força "igual ao original"** (referência `docs/REFERENCIA_ART_TRUCK_BATTLE.md` §2: no ATB quase não há batida dura;
  quem leva a batida lateral é **empurrado para a faixa vizinha**, com fumaça nos pneus). Regras (`sim/collision.gd`):
  - **Caminhão × caminhão de lado**: batida lateral acima de 2,5 m/s → quem entrava na faixa do outro (mais momento lateral)
    **empurra o outro uma faixa** para o lado (a faixa alvo dele muda; ele vai sozinho, com fumaça nos pneus por 0,9 s).
    Quem empurra precisa de **75% da massa** do outro; senão **quica de volta** para a própria faixa (Canter contra caminhão
    pesado). Encostado na mureta (acostamento) ou com a faixa vizinha fechada por evento → não sai do lugar e o outro quica.
    **Pode ser empurrado para o acostamento** (lento): é o "empurrão para fora" do GDD. **Confirmar com o Marco.**
  - **Caminhão × carro do trânsito**: troca de momento com restituição 0,45. Acima de 3 m/s de diferença o carro é
    **arremessado** (estado na simulação: `TrafficSim.Car.out_t/vx/yaw/yaw_rate/y/vy`, física em `sim/thrown_car.gd`): sai da
    linha do caminhão escorregando de lado, gira, quica nas batidas acima de 9 m/s (até ~0,7 m), bate na mureta e, quando
    para, o motorista endireita o carro e volta a andar. O caminhão de 12 t perde só a parte do momento que o carro leva
    (~1,5 m/s numa batida de 10 m/s). **Ônibus (12 t) não voa**: é empurrado e segura muito mais o caminhão.
  - Tudo determinístico (roda igual no servidor); online o snapshot leva giro e altura de cada carro (protocolo 3).
- **Freada forte** (`sim/hard_brake.gd`, já do WIP): freio ≥ 70% acima de 60 km/h perdendo ≥ 9 km/h por segundo. Só estado
  (não muda a física): chiado do freio, "pssh" do freio a ar ao soltar (se perdeu ≥ 4 m/s), fumaça branca nas rodas
  de trás, marcas pretas no asfalto (um MultiMesh), tremor leve e vibração no começo. Ícone vermelho no HUD.
- **Buzina**: tecla **H**, botão **X** do controle, botão **BUZINA** dourado na tela (entre as setas, do lado do polegar
  esquerdo). Segurar = som contínuo (a buzina básica) ou a melodia da peça instalada (buzina musical). O carro do trânsito
  **até 55 m à frente na mesma faixa sai da frente** se tiver faixa livre (efeito na simulação; os bots não buzinam).
  Vai pela rede (comando + bit no snapshot); os outros caminhões tocam com volume pela distância. Ícone dourado no HUD
  (seta · buzina · seta, como no original).
- **Visual das batidas** (`road3d/impact_fx.gd`): faíscas em risco presas ao caminhão (de frente saem pelos dois cantos,
  porque a câmera atrás do baú não vê o nariz), clarão rápido no ponto do impacto, até 64 pedaços (cromo, aço, lanterna
  vermelha/âmbar, vidro) num MultiMesh só (1 chamada), saindo com o embalo do caminhão por cima/do lado do baú,
  chacoalhada do caminhão atingido e tremor da câmera. Shaders aquecidos na largada (sem soluço na 1ª batida).
- **Chave nova em Opções > Gráficos: "Faíscas, pedaços e fumaça dos pneus"** (`Settings.fx_impact`): desliga faíscas,
  pedaços, peças caindo, chacoalhada/tremor das batidas e freadas, fumaça e marcas. A qualidade gráfica corta a
  quantidade (pedaços/faíscas ×0,4 / ×0,7 / ×1; fumaça 14 / 24 / 34 puffs).
- **Sons em camadas** (`audio/race_audio.gd`): pancada leve/pesada + estrondo de lataria (≥ 7 m/s) + lata com lata na lateral
  + pedaços espalhando (≥ 5 m/s) + peça quebrando; carro arremessado = lata fina + capotando (≥ 9 m/s) + vidro (≥ 12 m/s).
  Batidas dos outros caminhões agora se ouvem, mais baixo com a distância (até 150 m). 4 sons novos gerados no ElevenLabs
  (`truck_body_slam`, `truck_side_bang`, `chrome_debris_scatter`, `car_tumble`).
- Números em `docs/BALANCEAMENTO.md` (seção "Batidas: força e arremesso").

## 2026-10-19 — T-146: barreiras, placas e "Placão" de `docs/Novas Melhorias` (Royalty Free, no AI)

- **O pacote "Metais" não é guard-rail**: são barreiras de OBRA listradas e cavaletes. Por isso a **mureta contínua** e o
  guard-rail do litoral continuam os feitos por código (seguem as curvas sem emenda e custam 0 chamada a mais); as barreiras do
  pacote entram onde fazem sentido: obras (fileira contínua no lugar dos cones espaçados, depois do afunilamento), acidente
  (cavaletes + destroços), estreitamento (muro onde a faixa acaba) e bocas dos túneis (muro listrado na ponta da mureta, como
  nas vias expressas japonesas). A simulação não muda: as peças ficam no intervalo fechado que ela já usa.
- **Placas**: só a geometria do pacote (chapas com borda e poste); as faces continuam as japonesas fictícias da T-130 (a
  textura do pacote é uma captura de tela de propaganda com placas ocidentais). Octógono, braçadeiras e cintas ficaram de fora
  (o Japão não usa octógono na via expressa; braçadeiras ficam atrás da placa e eram 70% dos triângulos).
- **Placão** = pórtico de treliça americano: a treliça substitui as vigas de caixa dos pórticos e vira as pernas dos
  **outdoors** novos; as placas americanas (I-96, Detroit) não entram. **Outdoors** com arte trocável em PNG (4 artes fictícias
  nossas: 銀河運輸, 街道ラーメン, 安全運転, デコトラ祭), ~1 a cada 1,15 km, acesos à noite (sem luz por pixel). Proposta: o Marco
  pode trocar as artes (`game/assets/scenery/billboards/` ou `user://billboards/`).
- O vidro com moldura do `Grade1.png` (mesmo `.rar`) passou para a barreira de som do viaduto.
- Materiais feitos no código pelo NOME do material do .glb (`RoadsideKit`); peças pequenas de modelos diferentes juntadas por
  bloco de pista e por material (`MeshBatch`): 1 chamada por bloco visível. `--no-kit` volta ao visual antigo (comparar/medir).
- A barreira listrada tem um pouco de brilho próprio (tinta refletiva), mais à noite; a textura original é muito escura no
  renderizador Compatibility, então a cor foi clareada (×1,3).

## 2026-10-19 — T-152: batida no trânsito custa velocidade (pedido do Marco, F1)

- **Penalidade arcade na simulação** (`sim/collision.gd`, vale offline, bots e online): além da troca de momento da T-141,
  o caminhão fica com no máximo `velocidade_antes × (1 − penalidade)`. De frente na traseira do carro **25–40%** (cresce
  com a força entre 2 e 12 m/s de diferença), **raspão lateral 8–15%** (entre 1,5 e 6 m/s), veículo de mais de 3 t
  (**ônibus**; vale para futuros caminhões do trânsito) **× 1,35**. Não existe caminhão/van grande no trânsito hoje (a "van"
  é do tipo carro, 1,5 t). Números em `docs/BALANCEAMENTO.md`.
- **Tranco de 0,6 s** (`TruckSim.jolt_t`): acelerador sem efeito (o motor não puxa; o freio funciona; o freio-motor entra
  como ao soltar o pé), o caminhão **balança** (arfagem na batida de frente, rolagem no raspão; `road3d/impact_fx.gd`, no
  relógio da tela, não depende da chave de efeitos) e a câmera acompanha um pouco (depende da chave). **Velocímetro
  vermelho** enquanto dura (`ui/race_hud.gd`). O tranco também é a recarga: **uma penalidade por batida**, mesmo com
  contatos em ticks seguidos (ou outro carro dentro dos 0,6 s).
- **Online**: o tranco vai no snapshot em ticks (+1 byte e 2 bits por caminhão) → **protocolo 4** (gere o APK de novo).
  O cliente suaviza o recuo do 1º snapshot com a batida (até 6 m) em vez de teleportar.
- Só batida com o **trânsito**. Batida caminhão × caminhão e veículos parados dos eventos continuam como antes
  (**confirmar com o Marco** se quer o tranco também nelas).
- **Efeito colateral a decidir**: o câmbio automático não reduz marcha depois da batida (fica na 6ª a ~60 km/h e
  recupera devagar), então uma batida de frente de 40% a 100 km/h custa ~10 s numa reta (raspão ~2–3 s). Com redução
  automática ("kickdown") custaria ~7,5 s. Não mexi no câmbio sem o Marco decidir.

## 2026-10-19 — T-154: ferrovia ao lado da rodovia, trens e viadutos de trem (pedido do Marco, F3)

- **Origem dos modelos**: a busca não achou nenhum pacote de ferrovia (nem em `docs/`, nem em Downloads, que agora está
  vazia: `Tunnel.obj`, `van.abc` e os zips sumiram). Tudo da ferrovia é **feito por código** em
  `blender/scripts/build_railway_kit.py` (determinístico), menos o **bonde**: o CAF Urbos 3 de `docs/Modelos Melhorados/`
  (SKETCHFAB Standard, royalty free, crédito não obrigatório), sem o interior, 71 mil → 6,9 mil triângulos, **verde de
  Kaohsiung trocado por amarelo** (a ideia do "trem amarelo em paralelo" do Art Truck Battle, sem copiar) e logotipos apagados.
  O trem de carga (locomotiva vermelha com faixa creme e frente amarela, contêineres de cores lisas) é fictício.
- **Onde** (tabela em `docs/INVENTARIO_MODELOS.md`): sempre do lado da terra (esquerda; no litoral o mar fica à direita), longe
  da mureta, das árvores (até ~23 m) e dos outdoors (26 m): 36–40 m do centro da pista. Fica fora dos trechos de 2 faixas que a
  T-153 está fazendo (litoral 2.270–2.890 m com a ponte; montanha 650–1.190 m com o túnel antigo) e entra/sai do morro do túnel
  da montanha por uma boca própria. Na cidade a linha é elevada na altura da via expressa e passa ao lado da caixa do túnel.
  **Viaduto de trem por cima da pista** na cidade (1.500 m) e na montanha (240 m, logo depois do pedágio), 8,5 m acima do
  asfalto; os prédios da cidade que cairiam em cima dele são retirados (`CityBuilder.keep_out`; o sorteio dos outros não muda).
- **Quando passa o trem** (`road3d/rail_traffic.gd`): só visual, sem colisão nem efeito na corrida, relógio próprio (não vai
  pela rede: cada jogador vê os seus trens). O 1º trem passa ~10 s depois da largada; depois um a cada 22–40 s, marcado para
  cruzar com o jogador 7 s depois, no mesmo sentido (o caminhão ultrapassa o trem, ou o trem ultrapassa quem está parado) ou no
  contrário; cada sentido anda na via da esquerda (mão inglesa, como no Japão). No viaduto que cruza a pista, um trem de carga
  é marcado uma vez por corrida para estar em cima da pista quando o jogador passar embaixo. Trem principal: carga no litoral e
  na montanha, bonde amarelo na cidade (o outro aparece em ~30% das passagens).
- **À noite**: janelas do bonde acesas, faróis e lanternas da locomotiva, brilho do farol (quadrado aditivo, sem luz real).
- **Celular**: via, trilhos, muro, fios, tabuleiro, pórticos, pilares e bocas usam UMA textura (`rail_bed.png`, 1024 px) e
  ficam juntos num bloco de 300 m = 1 chamada de desenho por bloco visível, corte a 560 m (400 m no modo baixo); fios só a
  partir do modo médio; pórticos a cada 100 m no modo baixo; trens num MultiMesh por modelo (no máximo 5 chamadas com trem
  à vista, nada sem trem), vagão a mais de 700 m não é desenhado. `--no-rail` desliga tudo (comparar/medir).
- **Pendências do Marco**: confirmar o uso do bonde (licença Sketchfab Standard) e a pintura amarela; aprovar onde ficam as
  linhas e os viadutos, a frequência dos trens e a pintura do trem de carga; **som** do trem (não existe; proposta de 2 sons
  no ElevenLabs: passagem de trem de carga e apito japonês curto — não gerados).

## 2026-10-20 — T-156: abertura "frente a frente", campanha 1 contra 1 e comboio (pedido do Marco, G1)

- **Decisão do Marco**: campanha sempre 1 contra 1; amigos 2 a 4, com 3–4 no modo **comboio** (trânsito mais leve).
  Corrida rápida ficou com 4 caminhões (não citada; confirmar).
- **Onde é a cena**: um cenário pequeno montado 400 m abaixo do mundo da corrida (`DuelStage.ORIGIN`), com o céu, a
  névoa e o sol da rota; os 2 caminhões DE VERDADE (mesmos nós da corrida) são levados para lá e voltam para a pista no
  fim. Noite e fim de tarde (`TimeOfDay.headlights`) = área de descanso; dia = praça de pedágio. Nada de modelo novo:
  caixas juntas por material (MeshBatch), `toll_gate.glb`, pinheiros, barreiras e outdoor do kit da T-146.
- **Tempos** (`DuelPlan`): frente a frente 1,4 s · jogador 1,8 s (para-choque, viseira/andon, mural) · rival 2,0 s
  (viseira/andon, para-choque, mural; buzina de provocação) · VS 1,2 s (tambor) · contagem 3 s (alinhamento 1,4 s +
  corte lateral de sempre). Total 9,4 s. Pular = vai direto para a contagem.
- **Revanche** = mesma rota e mesmo rival da última abertura mostrada (guardado só na memória: fechar o jogo zera).
  Online a sala não volta ao lobby depois da corrida, então a regra "mesma dupla e mesma rota" do servidor fica pronta
  mas ainda não acontece.
- **Grid**: largada lado a lado a 30 m do começo da pista. 1 contra 1 com a faixa do meio livre (jogador à direita,
  rival à esquerda); 3–4 = três lado a lado + 1 atrás. Antes os caminhões de trás (−14, −28, −42 m) eram desenhados todos
  em z = 0, um em cima do outro, e a câmera da contagem ficava em cima do baú do jogador.
- **Rival**: 8 s sem duelo depois da largada, não fecha quem está no acostamento e não anda abaixo de 80% do ritmo
  dele para ficar ao lado (antes, lado a lado, os dois estouravam o prazo em todas as rotas). Ver `BALANCEAMENTO.md`.
- **Faixa**: brasão com 1 kanji na cor do caminhão no lugar do retrato (não há retratos); nome do motorista (Opções >
  nome do jogador; online o nome da sala), nome do caminhão (jogador: Ginga-maru 銀河丸, o andon dele; rivais: nomes
  novos), destaque calculado das peças e uma fala curta original em pt-BR.


## 2026-10-20 — T-166: licenças dos modelos de terceiros liberadas pelo Marco

- **Decisão do Marco (2026-10-20):** "todas [as licenças dos modelos de terceiros] podemos usar, pode usar sem preocupação".
- Vale para: `Tunnel.obj` (T-130), `van.abc` (T-130), o túnel de `docs/Modelos/Road_pontes` (T-159), o bonde
  `kaohsiung_circular_light_rail_caf_urbos_3` (T-154) e os demais modelos de terceiros.
- Consequência: a parte de **licença** deixa de ser pendência. Continua valendo o que já está em `game/assets/LICENCAS.md`
  (crédito do autor onde o arquivo indica) e a escolha de uso de cada item, que segue como pendência de design.
- `Tunnel.obj` e `van.abc` não estão mais no PC (pasta Downloads vazia): para usá-los, o Marco precisa recolocá-los em `docs/Modelos/`.


## 2026-10-20 — T-165: listas do menu/garagem rolam arrastando o dedo sobre os cartões

- **Problema (Marco, APK no celular):** escolher cabine/modelo/peças arrastando o dedo "às vezes não vai".
- **Causa:** no Godot 4.7 o `ScrollContainer` só rola pelo toque se receber o evento; botões, cartões e painéis vêm com
  `mouse_filter = STOP` e seguram o toque. O arraste só funcionava começando nos vãos entre os cartões.
- **Regra nova:** toda lista com rolagem usa `TouchScroll` (`game/scripts/ui/components/touch_scroll.gd`) no lugar de
  `ScrollContainer`. Ele troca STOP por PASS em tudo que estiver dentro (inclusive o que for criado depois), menos
  controles com arraste próprio (slider, barra, campo de texto, outra lista), e fica ele mesmo STOP (o toque não vaza
  para o palco 3D atrás).
- **Zona morta de 10 unidades** (tela base 960×540, ≈ 20 px no celular): toque com o dedo tremendo continua sendo toque;
  passou disso vira rolagem e o cartão **não** é selecionado ao soltar.
- No PC: clicar e arrastar com o mouse sobre um cartão também rola a lista (já rolava nos vãos); clique simples,
  roda do mouse, teclado e controle continuam iguais. Teste: `game/tests/test_touch_scroll.gd`.


## 2026-10-21 — T-169: modelos de docs/Modelos aplicados (com T-163 e T-164)

- **Pedido do Marco:** usar o que fizer sentido de todos os arquivos de `docs/Modelos` (novos: `Agua`, `Arvore`,
  `Fundo Montanha Gelo`, `poste`; e os antigos). Licença liberada para todos. Créditos em `game/assets/LICENCAS.md`.
- **Montanhas do horizonte** (`blender/scripts/build_backdrop_kit.py`, `road3d/backdrop_kit.gd`, `CityBuilder._massifs`):
  o relevo de 6,3 milhões de triângulos virou um mapa de altura 512 x 512; os 4 maiores maciços foram refeitos como malha
  de 899 triângulos com a neve marcada na cor por vértice. No jogo: montanha 16, litoral 10 (só do lado da terra), cidade
  6; 750–1.250 m de largura, pé a 260–560 m da pista (empurrado para fora onde a pista faz curva). Neve: cheia na
  montanha, só nos picos no litoral e na cidade; à noite azulada. 4 chamadas (antes 1).
- **Mar:** o mapa de normais das ondas vem da placa "Water Pack Ozero" (alturas → normal 512 px repetível), no mesmo
  shader de antes.
- **Árvore de folhas** (`blender/scripts/build_tree_kit.py`): Gleditsia de 436 mil → 279 triângulos (tronco reduzido +
  20 tufos em cartões cruzados; textura 512 px com 4 tufos renderizados da copa original), 6,5 m. Cidade: no lugar da
  redonda; montanha: 25% (entre os pinheiros); litoral: 20% do lado da terra (as palmeiras continuam).
- **Poste:** o poste de energia da T-163 ganhou a coluna de concreto (raio 0,18 → 0,10 m), a caixa e o suporte em U do
  poste novo (222/256 triângulos). Os cabos e as placas de ponto de ônibus de Helsinque do arquivo não entram.
- **T-163 (trazido do worktree parado):** pilar em T da Ponte A nas pontes/viadutos, guard-rail em W varrido na curva do
  litoral, postes de energia com fios na montanha e no litoral (lado da terra, a 17 m, a cada 35 m).
- **T-164 viaduto rodoviário por cima** (`road3d/overpass_layout.gd`, `overpass_3d.gd`): módulos de 10 m da seção da
  crista da Ponte A (482 triângulos perto da pista, 68 longe), reto e plano até 320 m de cada lado (para antes se for
  passar baixo sobre outro trecho da rota), pilares em T a cada 40 m perto e colunas longe; vão livre ≥ 7,6 m medido no
  ponto mais alto da pista embaixo (cidade fica com ~9,3 m por causa da rampa). Cidade 2.050 m (antes do trecho antigo
  de 2 faixas), montanha 2.580 m (passa sobre a pista e a ferrovia). Postes, árvores, placas e prédios saem de baixo; os
  fios de energia são cortados ali. 1 chamada por viaduto à vista.
- **T-164 semáforos de faixa** (`road3d/tunnel_signals_3d.gd`): pórtico na boca e a cada 200 m de cada túnel, um sinal
  por faixa (2 no túnel antigo); X vermelho se um evento de faixa fechada (acidente, obra, estreitamento) começa até
  600 m depois do pórtico ou já fecha a faixa ali; senão seta verde. Usa a mesma lista de eventos da simulação (online
  também). 2 chamadas por túnel à vista.
- **Ficou de fora:** pórtico "Outdor" (placas reais da Califórnia, já temos pórticos), ponte pênsil (estreita, europeia),
  ponte A inteira como pista, túnel do arquivo inteiro (reto; virou referência), Canter `canter.obj` (extraído de outro
  jogo e o Canter do JAC já existe), carreta do Kenworth (2 milhões de triângulos; proposta para outra tarefa),
  `Tunnel.obj`/`van.abc` de Downloads (não estão no PC; o túnel de `Road_pontes` é o mesmo arquivo).
- **Custo medido** (modo médio, noite, sem vsync, 6 pontos; `bash tools/measure_t169.sh`): chamadas +6 a +11,
  triângulos +0 a +19 mil (máximo na cidade perto do viaduto), textura +0,6 a +0,8 MB, FPS igual dentro do ruído do PC.
- **Confirmar com o Marco:** quantidade/altura das montanhas e a neve no litoral/cidade; mistura das árvores; lugar dos
  2 viadutos; se o semáforo deve mostrar também a seta amarela (troca de faixa) além do X.
## 2026-10-20 — T-170: som da seta (pisca) ao tocar em < ou > (pedido do Marco)

- **O que "seta" é no jogo**: o pisca de troca de faixa que JÁ existia (ATB-1): 1º toque em < / > (A/D ou setas do
  teclado) liga a seta (`TruckSim.signal_dir`, 4 lâmpadas âmbar no `TruckNode`, setas no HUD); 2º toque no mesmo lado
  dentro de 1,5 s troca de faixa. O pedido "quero som de seta, quando eu clico nele" foi atendido nesse pisca, **sem
  botões nem teclas novas** (Q/E e botões de pisca separados ficaram de fora: seriam um segundo pisca na tela, confuso).
  Se o Marco quiser um pisca manual que fica ligado até desligar, é outra tarefa (ver STATUS, pendências).
- **Ritmo**: o pisca passou de ~3 Hz (relógio global) para **~1,5 Hz** (0,33 s aceso / 0,33 s apagado, como um
  caminhão de verdade) e **começa aceso no toque** (antes podia demorar até 0,16 s; as setas curtas dos bots às vezes
  nem acendiam). Lâmpadas, HUD e som usam o mesmo `SignalBlink` (`scripts/truck/signal_blink.gd`). Na janela de 1,5 s
  a lâmpada acende 3 vezes.
- **Som** (`scripts/audio/turn_signal_audio.gd`, só do jogador): `turn_signal_tick` (relé) a cada acender (tom normal)
  e apagar (tom 0,86, mais grave), em sincronia com a lâmpada — por isso NÃO é um arquivo em loop (o ritmo de um loop
  gerado não bateria com a lâmpada); `turn_signal_switch` (alavanca) a cada toque em < ou > (borda de
  `TruckSim.tap_prev`; não usa `lane_changes`, que online pode contar o mesmo toque duas vezes na reconciliação).
  Barramento SFX: volume de efeitos e mudo das Opções valem. Gerados no ElevenLabs (~0 créditos visíveis; conta em
  61.234 de 131.000).
- **Só apresentação**: nada mudou em `sim/` nem na rede. Online os piscas dos outros já apareciam (o `signal_dir` vai no
  snapshot); o som é só da sua seta. Ideia anotada: ouvir baixinho a seta do rival ao lado.

## 2026-10-21 — T-171: prévia de peças na garagem e pneus sobre a plataforma (pedido do Marco)

- **Pneu "enterrado"**: os .glb estão certos (pneu em y = 0 nos 18 modelos, medido por
  `tools_dev/measure_wheel_ground.gd`), mas a plataforma giratória do galpão (`garage_hall.glb`, malha `turntable`) tem
  10 cm de altura e o caminhão nascia no piso (y = 0): o pneu afundava 10 cm dentro do disco. Agora o `GarageStage`
  mede o topo da plataforma e o ponto mais baixo dos pneus (`TruckGround`) e sobe o caminhão (`floor_y`, ~0,10 m).
  Vale para garagem, lobby e o fundo antigo do menu (todos usam o `GarageStage`). **A corrida não muda** (o
  `TruckNode` continua com o pneu em y = 0 na pista).
- **Prévia** (`ui/garage_preview.gd` = estado, `ui/garage_preview_ui.gd` = tela): tocar/clicar num cartão de peça não
  instalada (ou chegar nele com setas/Tab/controle) monta a peça no caminhão no lugar da do mesmo encaixe, leva a câmera
  para a vista dela (calotas: vista da roda, girando) e mostra a faixa **PRÉVIA** no topo do painel direito (fora da
  rolagem, para não cobrir a peça) e a etiqueta "◉ PRÉVIA · nome" no alto da tela. Botões: **COMPRAR E EQUIPAR**
  (compra e já instala; desligado com o motivo se faltar Fama/dinheiro), **EQUIPAR** (já é sua) e **VOLTAR AO ATUAL**
  (ou Esc / B). Trocar de encaixe, de aba ou sair da garagem volta ao equipado. Nada entra no perfil até comprar.
- Arrastar a lista sobre um cartão continua rolando (T-165): só conta como toque se o dedo soltar a até 12 unidades de
  onde apertou; toque nos botões do cartão fica com o botão.
- **Cores travadas por Fama** agora podem ser tocadas para ver no caminhão (antes ficavam desligadas); continuam sem poder
  aplicar. Cores liberadas, luzes e adesivos já aplicavam na hora (grátis), então não precisam de prévia.
- **Mecânica** (motor, turbo, escape, freio-motor, pneus esportivos) não tem peça visível no caminhão: a prévia continua
  sendo o efeito em texto (peso, 0–100, destaque). Os escapamentos altos são peça de encaixe e têm prévia 3D.
- Decisão do Claude (confirmar com o Marco): o botão da faixa compra **e instala** de uma vez; o cartão continua com
  COMPRAR (só comprar) como antes.
## 2026-10-21 — T-172: peças "deluxe" (amostras de acabamento fino) — PROPOSTAS, Marco valida

- **Pedido**: "muito detalhe para as peças como neon, pisca, [estura], baú em cima da cabine igual ao Bakusou Dekotora
  Densetsu". **"estura"** foi lido como **estrutura lateral** (a サイドバンパー, armação cromada com luzes embaixo do baú)
  **e estribo** (degrau da cabine): saíram as duas peças. Se era "escapamento", os escapamentos altos cromados já existem
  (`kw_exhaust_stacks`, T-126). **"baú em cima da cabine"** = a caixa de luz alta (andon "Ichibanboshi" 一番星) sobre o
  teto da cabine, virada para a frente.
- **6 amostras** (`blender/scripts/accessories/deluxe.py`, até 6.000 triângulos cada, marcadas `tier: "deluxe"` no
  catálogo): andon de cabine 一番星, coroa de lanternas de ônibus, neon de chão, estrutura lateral cromada, estribo
  iluminado, barra de 16 lanternas. Entram como **opções a mais** nos encaixes que já existem (andon, luzes de teto, saias,
  degraus, lanternas traseiras); as 42 peças antigas continuam iguais.
- **Encaixe novo `underglow` ("Neon de chão")**: o neon de chão fica embaixo do chassi e pode ser usado junto com as saias.
- **Luz que acompanha dia/noite**: o brilho no asfalto (neon de chão e luz de cortesia do estribo) e a face de acrílico do
  andon seguem a mesma força das luzinhas (`TruckNode.set_lights_on`): de dia o chão quase não brilha (0,04) e o acrílico
  fica em 1/4; de noite e nos túneis acendem. As lentes âmbar piscam com o padrão de luzes escolhido na garagem.
- **Preço/peso/Destaque**: propostas em `docs/BALANCEAMENTO.md` (seção T-172).
- **Pendente do Marco**: olhar `docs/capturas_t172/` e dizer se o nível de acabamento está bom e se seguimos para mais
  peças (frente: para-choque/viseira/grade; traseira: andon traseiro; laterais: painéis "uroko" no baú).

## 2026-10-21 — T-177: rolagem das listas refeita (PC e celular) e DECORAÇÃO com seções

- **Causa** (relato do Marco: "no PC a lista segue a seta do mouse e não o scroll"; "no celular não chego nas peças"): o
  arraste nativo do `ScrollContainer` ficava preso em "arrastando" quando o botão clicado redesenhava a lista (a garagem
  redesenha em todo clique; o "soltar" sumia junto com o botão). Depois disso a lista seguia o mouse sem botão e desfazia a
  roda. No celular, os 28 encaixes de PEÇAS ficavam no fim de uma lista de ~2.700 unidades, depois de pintura, luzes e adesivos.
- **Rolagem** (`TouchScroll`, vale para garagem, Mercado, Opções e lobby): o arraste agora é do próprio `TouchScroll`.
  Só rola com botão esquerdo/dedo apertado; roda do mouse rola 1/8 da altura visível por clique e não mexe mais na câmera
  da garagem quando o mouse está sobre a lista; arrastar com o mouse também rola no PC; soltar com o dedo correndo dá
  embalo; tocar durante o embalo só para a lista. Toque parado (até 10 unidades) continua selecionando.
- **Prévia (T-171)**: arrastar sobre um cartão de peça não abre mais a prévia (antes abria se o dedo andasse até 12 unidades).
- **DECORAÇÃO** (mudança de tela, sem mudar regras do jogo): barra fixa **PEÇAS / PINTURA / LUZES / ADESIVOS** logo abaixo
  das abas, fora da rolagem; abre em PEÇAS. Os encaixes vêm primeiro, em 2 colunas, agrupados por lugar (FRENTE, TETO,
  LATERAIS, TRASEIRA), com ✔ e cor dourada quando há peça instalada (o nome da peça instalada aparece no painel da direita).
  O resumo (destaque, massa, proteção) foi para o fim da seção PEÇAS. Decisão do Claude; o Marco confirma no aparelho.

## 2026-10-21 — T-178: turbina sem "som de música", motores mais caminhão, V8 de monster truck (pedido do Marco)

- **Turbina**: o assobio é sopro de ar com um assobio metálico fraco por cima (não uma nota). O tom sobe só ~6 semitons
  com o boost (0,85→1,2; antes 0,8→1,5). O "pssh" é um sopro pneumático, sem a vibração "stu-tu-tu".
- **Motores**: 6 cilindros e perfis de escape = diesel de caminhão pesado (semi truck). **V8 = monster truck de corrida**
  (marcha lenta picada, estalos e rasgado nos escapes abertos). Prompts em `docs/AUDIO_ELEVENLABS.md`.
- **Regra para prompts de som**: não usar palavras que puxam tom ou ritmo (whine, constant pitch, siren, chirp, flutter,
  rhythmic, drone). Gerar 2 a 3 versões em `--out-dir` e escolher por análise antes de pôr no jogo.
- **Pendente do Marco**: ouvir (garagem > MECÂNICA > OUVIR, ou `audio_backup/t178_previas_ouvir/antes|depois`) e dizer
  qual som ainda não está bom.

## 2026-10-21 — T-179: montanhas nevadas e árvores da T-169 não apareciam na corrida — CORRIGIDO

- **Pergunta do Marco**: "os itens que coloquei (montanha, árvores...) não foram implementados?". Estavam no jogo e no APK
  (conferido dentro do `kaido-bakuso-debug.apk` de 2026-10-21 e num `.pck` exportado), mas **não se viam**:
  1. **Bug**: os 4 maciços (`mountain_a..d.glb`) saíram **do avesso** do Blender (`recalc_face_normals` numa casca aberta
     escolheu "para baixo"; 899 de 899 triângulos virados para baixo). O jogo mostrava o lado de dentro da encosta de trás:
     escuro, sem neve, parecendo "lâminas rasgadas". Corrigido em `build_backdrop_kit.py` e regerado.
  2. **Bug**: a câmera da corrida via só até **900 m** e os maciços ficavam a 0,6–1,2 km: o fundo deles era cortado.
     Agora `_cam.far = BackdropKit.CAMERA_FAR` (8 km). Custo medido no PC (modo médio, 6 pontos, noite): chamadas e
     triângulos iguais, FPS no ruído (com near de 0,2 m a precisão de profundidade quase não depende do "far").
     Depuração: `--view-far=900` volta ao antigo.
  3. **Visual (ajustado)**: a neblina do jogo (feita para 300–600 m) apagava as montanhas na tarde (litoral) e na noite
     (cidade). O shader da montanha tem neblina própria leve (`fog_disabled`; no máximo 35% de dia/noite e 50% na tarde) e
     a neve brilha um pouco à noite (luar).
  4. **Visual (ajustado)**: eram poucos maciços, pequenos e perto (6 na cidade, escondidos atrás dos prédios). Agora é
     uma cordilheira: 18 (montanha), 12 (litoral, lado da terra), 12 (cidade e corrida rápida); 1,6–3 km de largura, pé
     a 0,9–2 km da pista; modo baixo = metade. Neve: montanha cheia; litoral/cidade nas encostas altas (0,8; antes 0,45 =
     só as pontas). Continuam 4 chamadas de desenho no total.
  5. **Árvore de folhas**: já aparecia no litoral e na montanha, mas era minoria; agora 35% (antes 20% no litoral e 25%
     na montanha). Na cidade a pista é elevada e as árvores ficam lá embaixo (de noite quase não se veem): sem mudança.
- Viaduto por cima (2.050 m da cidade, 2.580 m da montanha), semáforos de faixa (túneis), postes com fios (litoral e
  montanha), guard-rail em W e mar com ondas **já apareciam**; viaduto e semáforos só existem nesses pontos/rotas.
- **Para o Marco confirmar**: quantidade, tamanho e neve das montanhas (`docs/capturas_t179/`).

## 2026-10-21 — T-181: câmera livre de exploração (pedido do Marco)

- **Online: desligada** (F1, `--freecam` e o botão da pausa não existem na corrida em rede). A outra opção era só congelar
  o visual local, mas o caminhão do jogador continuaria correndo no servidor sem comando (bateria/perderia a corrida) e a
  predição do cliente acumularia erro. Como a ferramenta é para achar defeitos do mapa, a corrida offline basta.
- **Congelar** = a cena da corrida pula o `_process` inteiro (simulação, bots, câmera, HUD, som do motor); o som geral fica
  mudo enquanto explora e volta como estava. Nada em `scripts/sim/` sabe da câmera livre.
- **Quem pode**: build de debug sempre (inclui o APK de teste: botão CÂMERA LIVRE na pausa); versão final só com Opções >
  Avançado > Modo explorador ou `--freecam`. No PC os sticks aparecem só com `--touch` ou com "botões na tela" (o projeto
  emula toque pelo mouse, então o Godot diz que o PC tem tela de toque).
- **Mira** sem física: o raio é testado contra os triângulos visíveis (o cenário não tem colisão). Para mostrar o `.glb`,
  as malhas copiadas dos kits guardam o caminho no `resource_name` e os lotes `MeshBatch` guardam a lista de peças (meta
  `pieces`); custo zero quando a câmera está desligada (só memória das listas, pequena).
- Teclas extras não pedidas: Esc também sai; T aceita metros (`800 m`); o nome do print também leva a rota.

## 2026-10-21 — T-183: carro do trânsito batido vira carro ACIDENTADO (pedido do Marco)

- **Antes**: o carro arremessado girava ~2 s e depois o motorista endireitava (0,9 rad/s) e voltava à velocidade de
  cruzeiro. **Agora** ele nunca volta a andar: desliza e gira até parar (6,5 m/s² enquanto está fora de controle,
  depois **9 m/s²** arrastando de lado; escolha do Claude para não deslizar ~90 m), fica no ângulo em que parou (não
  endireita), atravessado na faixa ou jogado no acostamento.
- Só vira acidentado quem é **arremessado** (batida a partir de 3 m/s, carro até 3 t). Encostão fraco só empurra e o
  ônibus nunca vira acidentado (regras da T-141, iguais).
- **Obstáculo na simulação** (`sim/wreck.gd`): o carro ocupa a pista pelo corpo **girado** (retângulo em volta do carro,
  pivô no eixo traseiro, igual ao desenho), não pela faixa. Caminhões batem nele com a mesma física de antes (de novo
  arremessa/empurra, ele para de novo e continua acidentado). Carros do trânsito atrás trocam de faixa ou freiam e esperam
  a vez; se não conseguirem frear, encostam, ficam atrás e o empurram um pouco (não atravessam). Carro parado não dá vácuo.
- **Bots**: enxergam o acidentado 1,2 s mais longe que um carro normal e desviam **na hora** (sem a demora de "preso no
  trânsito"). Sem faixa de rolagem livre, usam o acostamento vizinho para passar (escolha do Claude: antes ficavam presos
  para sempre atrás de um acidentado entre duas faixas). Ajuste junto: a freada planejada do bot para o limite das obras
  passou de 1,8 para 1,5 m/s² (o freio proporcional atrasava ~1,44 m/s, mais que a tolerância de 5 km/h; apareceu com o
  trânsito novo no teste das obras).
- **Some** quando está a **300 m** atrás do último caminhão (carro normal: 150 m) e volta como carro novo à frente do líder.
- **Visual** (`road3d/wreck_fx.gd`, só lê o estado): pisca-alerta nas 4 pontas (os modelos não têm seta separada: são 4
  lâmpadas âmbar feitas por código, com brilho), todas juntas no ritmo da seta (`SignalBlink`, ~1,5 Hz) pelo relógio
  visual; fumaça cinza leve saindo do capô por 12 s depois da batida (chave "Faíscas, pedaços e fumaça"); triângulo
  vermelho no chão **9 m atrás** do carro, colocado 3 s depois da batida e só quando o carro parou. Custo: 2 chamadas de
  desenho por acidentado + 1 do triângulo + fumaça nos primeiros 12 s.
- **Rede**: protocolo 8 (1 byte por carro no snapshot). Para o Marco confirmar: duração da fumaça, distância do triângulo,
  9 m/s² de arrasto, 300 m para sumir, bots usarem o acostamento.

### T-183 — números do carro acidentado confirmados pelo Marco (2026-10-21)
Marco aprovou: fumaça por 12 s, triângulo 9 m atrás (após 3 s), freada de 9 m/s² enquanto arrasta, sumir a 300 m atrás do último caminhão, bots usam o acostamento quando não há faixa livre.

## 2026-10-21 — T-186: todas as árvores, os 2 postes e personagens no cenário (pedido do Marco)

- **O que havia de verdade em docs/Modelos** (inventário por script, 821 arquivos): 1 espécie de árvore com 6 variações
  (Gleditsia), 1 poste de luz (os 14 postes iguais da Ponte A; o `poste/Utility_pole` é poste de ENERGIA, já usado na
  T-163) e 1 personagem (homem em pé escaneado, sem textura e sem esqueleto, que vinha como boneco de escala no pacote ROAD
  SIGNS). Nenhuma outra pasta com árvores, postes ou personagens foi achada no disco. **Se o Marco tinha outros arquivos,
  eles não chegaram em docs/Modelos.**
- **Árvores**: `RoadsideTrees` (road3d) planta bosques de 1 a 7 árvores (30% de outra espécie no meio), 15–34 m da pista,
  escala 0,8–1,3, giro aleatório, semente pela rota. Mistura por bioma em `RoadsideTrees.MIX`. ~1,9x mais árvores que antes
  (314–361 por rota). As árvores antigas da lista da pista (`Track.objects` "tree", em fila a cada 16 m) não são mais
  desenhadas (a simulação não usa); `--old-trees` volta a elas.
- **LOD**: 2 níveis por árvore (Gleditsia: 279–655 tri perto, 36 longe; por código: LOD1 com menos lados). Troca por bloco
  de 150 m a 140 m da câmera. Prédios não têm LOD (caixas de 12 triângulos).
- **Postes**: antigo (`lamp_post`) na praça do pedágio (0–420 m) e no litoral no nível do chão; da Ponte A (`lamp_bridge`)
  no viaduto da cidade, na serra e nas pontes (`Roadside3D.lamp_model`).
- **Pessoas** (`PeopleKit`): pedágio (4 funcionários + 1 trabalhador), viaduto que cruza por cima (5 em cada), abertura do
  duelo (2 motoristas + 5 clientes ou 3 funcionários). Sem esqueleto: o "parado" é balanço/respiração no shader. Estação de
  trem: **não** (a estação da cidade é um prédio fechado, ninguém apareceria). Passarela: o jogo não tem; o viaduto faz esse papel.
- **Retrato no duelo (G1)**: busto renderizado do mesmo boneco, camisa pintada com a cor do caminhão, nos DOIS lados
  (jogador espelhado), kanji do brasão num selo no canto. O Marco pediu para os rivais; o jogador ganhou o mesmo para a
  faixa não ficar desigual (**confirmar**).
- **Custo** (modo médio, dia, 6 pontos, sem vsync, `tools/measure_t186.sh`): chamadas +1 a +22 (≤ 6,5%), triângulos −0,7 a
  +15 mil, textura +0,7 a +1,0 MB, FPS 220–254 contra 229–271 (−1% a −10%, perto do ruído).

## 2026-10-21 — T-188 (etapa 1): cenário novo num trecho de cada rota — PRECISA APROVAÇÃO DO MARCO

- **Verificação das reclamações** (capturas `docs/capturas_t188/antes/`): montanhas "cones" já tinham virado maciços
  nevados na T-169/T-179, mas facetados, iguais de dia e sem vegetação (verdade em parte); grama plana e lisa até o
  horizonte (verdade); prédios flutuando sem base, mesma janela, alguns a 95 m do eixo e sobre o mar no litoral
  (verdade); árvores: bosques mistos com 2 LODs já vinham da T-186, mas o "brinquedo" (pinheiro/arbusto por código)
  continua (em parte); pedras = bloco cinza (verdade); estrelas = quadrados de ~7 px (verdade); noite preta (verdade);
  placas do pórtico: tinham texto (Label3D), mas fino, apagado à noite e sumindo além de 380 m (em parte); sem
  perspectiva aérea (verdade).
- **Trecho-piloto** (`road3d/scenic_zone.gd`): litoral 600–1.600 m, cidade 1.300–2.050 m, montanha 1.100–2.050 m;
  o relevo some suavemente em 140 m nas pontas. `--t188=off` volta tudo ao visual antigo (capturas/medidas);
  `--t188=all` liga na rota inteira (só para teste; **não aprovado**).
- **Terreno** (`terrain_field.gd` + `terrain_patch.gd`): grade alinhada à pista até 345 m; plano até 46 m (mureta,
  árvores, postes, ferrovia a 36–40 m), depois morros (montanha até ~110 m, litoral ~50 m). Outra parte da rota ou
  corredor de ferrovia/viaduto perto achata o chão (o morro nunca cobre pista). Textura: `terrain_detail.png` (512 px,
  4 canais em tons de cinza) × cores no shader. À noite um "luar" de preenchimento (o céu escuro quase não ilumina).
- **Montanhas em camadas**: morros (terreno) → cordilheira do meio por código a 0,6–1,3 km (`mountain_ridges.gd`,
  1 chamada) → maciços do horizonte (`massif_look.gd`: normais e cor suavizadas, rocha com estratos, floresta embaixo,
  neblina até a cor do horizonte). Floresta das encostas = cartões cruzados (4 triângulos) por MultiMesh.
- **Cidade** (`city_blocks.gd`, `city_look.gd`, `neon_signs.gd`): quarteirões com calçada (base), ruas com faixa
  tracejada, 1–4 prédios por quarteirão com recuo, parques, alturas crescendo para trás, 8 fachadas
  (`facade_atlas.png`, janelas por andar de 3,5 m e vão de 3 m, térreo com lojas perto da pista), telhados com
  platibanda, escalonados, caixa d'água, ar-condicionado, casa de máquinas, outdoor no telhado; letreiros de neon com
  kanji (nomes fictícios, `tools_dev/make_neon_atlas.gd`). Primeira fileira a 44 m (direita) / 62 m (esquerda) do eixo.
  Litoral: casas nos morros do lado da terra, com base de concreto que acompanha a encosta; skyline da baía agora
  sobre uma margem de terra.
- **Céu e noite** (`sky_dome.gd`, `atmos_tune.gd`, numa CÓPIA do `.tres`): estrelas de 1–2 px com brilho e cor
  variados, via láctea fraca, lua com mares, nuvens com lado iluminado e barriga escura; dia com zênite mais azul e
  horizonte enevoado; noite com luar azulado (0,85), horizonte azul com brilho de sódio da cidade, neblina na cor do
  horizonte. `fog_sky_affect` 0,35 → 0,12 (o céu já tem a bruma).
- **Escolhas do Claude a confirmar**: lugar e tamanho dos trechos; altura dos morros; neve dos maciços no
  litoral/cidade 0,8 → 0,5; recuo dos prédios; quantidade de janelas acesas; nomes dos letreiros.
- **Custo** (`tools/measure_t188.sh`, `docs/capturas_t188/custo.txt`): chamadas −1 a +10, triângulos +10 a +14 mil
  (+5%), textura +0,5 a +1,4 MB, FPS −3% a +3% no PC. Celular não medido.

## 2026-10-22 — Respostas do Marco (T-188 etapa 1, T-186, T-190)
- **T-188 etapa 1 aprovada**: prints, tamanho dos morros (montanha ~110 m, litoral ~50 m), neve dos maciços 0,8→0,5, prédios (44/62 m, janelas, letreiros) e refazer árvores/palmeiras de código + corrigir a pintura sobreposta no asfalto na etapa 2 (T-192).
- **Gleditsias adultas ralas / boneco com cara de manequim**: melhorar, mas NÃO agora (pendência anotada; ver ROADMAP).
- **Retrato do duelo**: mantido nos dois lados da faixa (jogador espelhado), decisão do coordenador por simetria e leitura do "frente a frente".
- **Personalização (T-190, docs/REFERENCIA_PERSONALIZACAO.md)**: cada lado do baú pode ter mural diferente; a loja terá **temas prontos** (Retrô, Kansai, Kanto, Gundam) além das peças soltas; **mestre da oficina** que conversa e dá dicas (texto); origem dos murais figurativos **em aberto** (IA, código/Blender ou arte livre); peças ficam para depois (algumas serão trocadas, outras acrescentadas).
- **Ideia de câmera/retrovisor (Marco)**: retrovisor para ver o rival atrás e câmeras de corrida estilo cinema (longe, média, com zoom). Registrada para o futuro; ainda não é tarefa.
- **Andon (texto)**: pendente de explicação ao Marco (é a placa luminosa do teto da cabine com texto, ex.: 一番星).

## 2026-10-22 — T-189: PC com Forward+ e qualidade Ultra; celular continua Compatibility; vida do cenário
- **Renderizador por plataforma**: PC = **Forward+** (`renderer/rendering_method`; é o padrão do Godot 4.7, por isso o
  editor apaga a linha do `project.godot` ao salvar: sem a linha = Forward+); celular = **Compatibility**
  (`rendering_method.mobile`, inalterado). O export Windows usa o do PC, o Android o `.mobile`. PC sem Vulkan cai sozinho
  para Compatibility e o Ultra some das Opções.
- **Qualidade Ultra** (`Settings.quality = 3`, `road3d/ultra_look.gd`): só existe com Forward+ (`UltraLook.available()`);
  no celular a qualidade é limitada a Alta e nada do Ultra roda. Liga: SDFGI (luz rebatida; VoxelGI não serve porque o
  cenário é gerado na hora), SSAO + SSIL, SSR, sombra suave do sol em 4 cortes (atlas 8192, 260 m), **FSR2 na
  resolução nativa** como antisserrilhado temporal (escolhido no lugar do TAA puro: mais nítido), glow mais forte,
  névoa volumétrica por hora (raios de sol no amanhecer/entardecer, halo nos postes à noite), profundidade de campo
  leve só na abertura do duelo, borrão de velocidade opcional (`fx_motion_blur`, desligado; o Godot 4 não tem motion
  blur de verdade: é um borrão radial nas bordas acima de ~80 km/h).
- **Cor por hora do dia** (`road3d/color_grade.gd`): LUT 3D (33³) em `adjustment_color_correction`, só no Ultra:
  amanhecer dourado, dia vívido/saturado, entardecer laranja/rosa, noite azul com neon. **Não existe amanhecer em
  nenhuma rota**: criei `data/time/dawn.tres` só para `--time=dawn` (decisão do Marco: usar em alguma rota?).
- **PC começa no Ultra**: instalação nova com Forward+ abre em Ultra; quem tinha Alta salvo sobe UMA vez para Ultra
  (chave `graphics/version = 2` no `settings.cfg`). Pode voltar em Opções.
- **Vida do cenário** (`Settings.fx_life`, "Vida do cenário" nas Opções; **desligada por padrão no celular**, ligada no
  PC), tudo só visual, determinístico por rota, fora da simulação e da rede, nunca obstáculo (`road3d/race_life.gd`):
  vento nas árvores/palmeiras/arbustos (cópia da malha com balanço no shader, sem mexer nos construtores), folhas
  caindo, bandos de pássaros de dia (gaivotas no litoral), chaminés de fábrica vermelho/branco com fumaça (litoral e
  cidade) e fumaça de vila (montanha), vapor de bueiro no acostamento, insetos nos postes à noite, sombras de nuvem
  (Decal; só Forward+), carros nos dois sentidos e pessoas nas calçadas das ruas da cidade ao lado do viaduto (trecho
  da T-188), buzina distante e ronco dos trens da T-154, som ambiente por bioma (cigarras, mar, cidade, sapos/grilos,
  pássaros; arquivo ausente = pulado; prompts em `docs/AUDIO_ELEVENLABS.md` seção 8).
- **Trânsito "do outro lado do canteiro"**: a rodovia do jogo **não tem pista contrária** (só 3 faixas num sentido,
  com mureta dos dois lados; postes e árvores ficam onde ela estaria). Não inventei a pista contrária: o trânsito
  contrário entrou onde já existe rua (cidade). **Decisão pendente do Marco** (ver resposta da T-189).
- **Chuva** (`fx_rain`, opcional, já existia): agora com céu cinza, pista mais molhada (no Ultra reflete as luzes),
  spray atrás de cada caminhão pela velocidade e respingos na pista (`road3d/rain_fx.gd`), som `amb_rain_loop` quando
  existir. Vale também no celular (só se o jogador ligar, como antes).
- **Custo medido** (RX 580, 1920×1080, sem vsync; `tools/measure_t189.sh`): ver `docs/capturas_t189/custo.txt`.
  Celular **não medido** (sem aparelho).

## 2026-10-22 — T-192 (T-188 etapa 2): cenário novo nas 3 rotas inteiras, árvores refeitas, pintura do asfalto
- **Rota inteira** (`ScenicZone`): `--t188=all` virou o padrão; `--t188=segment` (só o antigo trecho-piloto,
  `ScenicZone.pilot`) e `--t188=off` (visual antigo) ficam para comparar. Terreno com morros, cordilheira do meio,
  floresta das encostas, quarteirões/ruas/fachadas/neon, casas do litoral, pedras e placas com texto agora vão do km 0
  ao fim; o relevo nasce e morre suave nos 140 m da largada e da chegada (as emendas do meio sumiram). O morro continua
  achatado perto de qualquer parte da pista e dos corredores de ferrovia/viaduto (teste da T-188 roda agora na rota
  inteira); túneis, ponte e viaduto antigo intactos (a "caixa" de morro em cima da boca do túnel já existia e não foi mexida).
- **Vida da T-189 na rota inteira**: as ruas da cidade (carros/pessoas) seguem a zona; a quantidade de carros por faixa
  cresce com o comprimento (mesma densidade do trecho-piloto, no máximo 4x). Nomes `CityBlocks.START_L/START_R/STREET_M`,
  `AtmosTune`/"dawn" e `UltraLook.tune_tod` mantidos.
- **Árvores por código refeitas** (`build_foliage_t192.py`): pinheiro, cedro, árvore redonda, arbusto e os 3 coqueiros
  trocaram cones/esferas por galhos e tufos em cartões com textura (agulhas, folhas, folíolos) em volta de um miolo
  escuro, silhueta irregular, cor por galho e um tom por árvore (cor por cópia do MultiMesh). Continuam com 2 LODs e
  MultiMesh; mesmas alturas e mesma distribuição dos bosques da T-186. As 6 Gleditsias não mudaram (só ganharam o tom
  por árvore). **Pendências anotadas (não feitas):** copas ralas das Gleditsias adultas e o boneco-manequim do retrato.
- **Pintura "速度落とせ"**: era uma linha deitada de ~6,4 m numa faixa de 3,6 m (invadia as vizinhas). Agora as letras
  vão empilhadas no sentido da pista, 1a letra mais perto do motorista (como no Japão), fonte 80, dentro da faixa.
  Asfalto e "80"/setas inalterados. Observação: curvas de 0,9 exatos (cidade, km 0,4 e 0,7) não ganham a pintura nem a
  faixa amarela (float32 < 0,9); não mexi (muda o visual da faixa).

## 2026-10-22 · T-193 · Modelos novos (Vagoes, train, CARS, Cidade, Letras Japones e neon, Unico)

- **Trens**: a locomotiva americana (`train/`) vira a 2ª locomotiva de carga (azul, faixa creme; pintura nossa, o
  arquivo não tem cor). Os 4 vagões (`Vagoes/`, escala ~1:1,87 corrigida, rodas puxadas para os nossos trilhos) entram
  com 5 variações (toras feitas por código, contêineres de 3 cores). Todos usam o MESMO material/atlas da T-154
  (`rail_train`): nada de material novo. Cada trem de carga sorteia a locomotiva e 6–9 vagões (grupos de 1–3 iguais)
  pela semente da corrida (`RailTraffic.make_train(tipo, rng)`); sem rng = composição antiga (testes antigos). Som igual.
- **CARS**: 2 dos 3 carros entram no **trânsito** (e, por tabela, nos acidentados da T-183 e nas ruas da cidade da
  T-189); cabem no comprimento de 4,5 m da sim (4,45 e 4,15 m), a sim não muda. Escolha: trânsito e ruas, não carros
  estacionados (as ruas da cidade já são o "cenário" com carros). O SUV não entra (rasga ao reduzir). Os 3 vêm de um
  arquivo com nome "desirefx.me" e um logotipo Land Rover solto; usamos só a forma, pintura lisa, emblemas apagados.
- **Prédios (Cidade)**: os 8 prédios são milhares de painéis soltos (vidro em planos com alfa): nenhuma redução os
  mantém inteiros. Solução: casca leve (voxel remesh ou caixa) com a textura original ASSADA (Cycles) num atlas único.
  Entram em 30/40/45% dos lotes (fileiras 0/1/2+; metade em qualidade ≤ média), sempre dentro do lote com o recuo da
  T-188 (START_L/START_R/STREET_M iguais); o gerador próprio deixa ruas/lotes iguais, mas os lotes que viram modelo
  pulam os enfeites de telhado, então os prédios-caixa seguintes mudam um pouco (e mudam entre PC e celular). Longe
  (420 m) o trecho troca para caixas com o shader de fachada. Janelas escuras acendem à noite.
  "The City" (city.fbx, com textura) vira um bloco de torres ao longe (3 cópias a 820 m) só na rota da cidade.
  Não usados: The+City.obj (repete sem textura) e CIT.fbx (cidade OSM pesada que não casa com a pista).
- **Neon**: o pacote C4D não abre (formato Cinema 4D/Octane). Do `NeonText.blend` entram só os letreiros japoneses
  (o "Text messege"/"TEXT" do pacote ficam de fora), renderizados com os materiais neon do próprio arquivo num 2º atlas
  do `NeonSigns`: 1 em 3 letreiros usa o atlas novo (escolha sem número aleatório extra). Acendem à noite como os da
  T-188. **Placas de estrada não mudaram** (o pacote é de letreiros de loja).
- **Carro único** (`UniqueCar`): o Skyline aparece **uma vez por corrida, em cada rota**, estacionado num pátio de
  asfalto fora da mureta, com uma mancha de luz quente no chão (mais forte à noite), pintura azul brilhante e lanternas
  acesas. Só cenário (sem sim, sem rede, sem colisão): todo jogador vê no mesmo lugar porque depende só da rota.
  Lugar: primeiro ponto depois de 45% (litoral, lado do mar, 17,5 m), 22% (cidade, chão ao lado do viaduto onde não há
  muro de som, 26 m) e 45% (montanha, lado do morro, 17 m) da rota, com curva ≤ 1,0 e longe de túnel/ponte/viaduto;
  árvores e prédios ficam fora do pátio. Hoje: km 1,35 / 0,645 / 1,26.

## 2026-10-22 — Pedidos do Marco após a T-193
- **Todos os arquivos de docs/Modelos são royalty free** (inclui CARS); só é vetado o extraído de outro jogo.
- **Carro único (3 lugares)**: o Marco aprova DEPOIS do ajuste do mapa (T-195).
- **Fim da pista**: não pode acabar no "borrão preto"; deve parecer que chegou à cidade destino (cenário contínuo/"infinito"). Tarefa T-195.
- **Som dos caminhões**: mais próximo do real (T-197). **Bonde** com som diferente do trem (T-197).
- **Retrovisor + câmeras** (perto, longe, cinema, orbitando o caminhão): T-198.

## 2026-10-22 — T-197: motor diesel sintetizado e bonde com som próprio (pedido do Marco)

- **Bonde ≠ trem**: o bonde amarelo (`RailTraffic.Type.LRT`) toca o sino "chin-chin" (`tram_bell`) ao chegar perto
  (170 m) e um loop leve que acompanha o bonde com Doppler (`tram_run_loop`: zumbido elétrico, rodas no trilho, juntas,
  rangido fraco; toca até 260 m). O trem de carga continua com a buzina grave e o ronco (`train_horn`/`train_pass`).
- **Motor**: os loops do ElevenLabs (tom e ritmo mudando dentro do arquivo, esticados 0,78–1,40×) viraram **diesel
  sintetizado** (`tools/synth_truck_audio.py`): cada explosão de cada cilindro no tempo certo (6 em linha, V8 com o
  ronco irregular das bancadas, 4 cilindros no Canter), batida irregular da marcha lenta, estalido de diesel,
  ressonâncias do escapamento. Loops em 5 RPM fixos × acelerando/sem acelerar; o jogo mistura os 2 vizinhos e muda o
  tom no máximo ~±20% (o ritmo segue o RPM real do motor da sim).
- Troca de marcha: o ronco cai e volta (o motor perde a carga durante a troca) + "pfft" do câmbio a ar. Freio-motor
  (só com a peça) tem loops próprios por RPM. Escapes: reto/chaminés/cromado ganham o ronco rasgado; o cromado
  cortado estala ao tirar o pé. Ao parar: "tssss" do freio a ar. Pneus: rodagem que sobe com a velocidade; o vento
  muda de tom com a velocidade. Rivais: Doppler (±6%, feito à mão para ignorar cortes de câmera) e distância.
- **Cabine**: há o barramento `EngineCab` (abafado e grave) e a opção na cena de teste, mas **o jogo não tem câmera
  de cabine** (só atrás do caminhão). Se a T-198 criar uma câmera de dentro, é só ligar `EngineAudio.interior`.
- **Sem custo de ElevenLabs.** Prompts opcionais em `docs/AUDIO_ELEVENLABS.md` seção 9 (um `.mp3` com o mesmo nome
  substitui o sintetizado). Som antigo para comparar: `-- --engine-sound=old` ou "Som antigo" na cena de teste.
- Nada mudou na simulação nem na rede (o áudio só lê `rpm`, `throttle_now`, `shifting`, `boost`, `speed`).
- **Para o Marco ouvir e decidir**: `docs/audio_t197/` (antes × depois, mesmo roteiro de direção).
  Volume médio igualado ao antigo (acelerando −21,5 dBFS × −22,2 antes; lenta −30 × −28; o V8 com freio-motor fica
  ~2 dB mais alto que antes ao soltar, de propósito). `espectrogramas.png`: uma linha por arquivo, na ordem de
  `espectrogramas.txt` (antes primeiro); no novo dá para ver as harmônicas seguindo o giro e a queda em cada troca.

## 2026-10-22 · T-195 · Trem do Marco, serrilhado, fim da pista "infinito" e polimento

- **Trem do Marco** (`docs/Modelos/train/3d-model.fbx`, locomotiva diesel americana): já estava no jogo desde a T-193
  (`train_loco_b`), mas a redução para 5,2 mil triângulos tinha **derretido** o capô e a cabine (virou uma cunha azul
  irreconhecível) e ela só puxava metade dos trens. Refeita: corpo com a forma exata do arquivo (só truques/rodas
  reduzidos, 6 mil tri), pintura azul com faixa creme e filete vermelho seguindo a altura (antes manchas diagonais).
  Agora **lidera o 1º trem de cada rota** (inclusive na cidade, onde o trem principal é o bonde), o trem do viaduto que
  cruza a pista e 75% dos outros trens de carga; 35% vêm com 2 locomotivas dela. Intervalo entre trens 22–40 s → 18–32 s.
  Na cidade o 1º trem passa a ser de carga (o bonde vem depois, 40%). Como reconhecer: a locomotiva AZUL com faixa
  creme na frente do trem (a vermelha é a da T-154). Os vagões das pastas `Vagoes` continuam como na T-193.
  `Rail+Track` continua sem uso (a via do jogo é contínua e texturizada).
- **"Serragem"** = interpretado como (1) o chuvisco de pontinhos brilhantes no asfalto molhado à noite (aliasing
  especular: rugosidade baixa × textura de rugosidade com grão) e (2) bordas serrilhadas (sem antisserrilhado na média,
  que é a do celular). Correções: sem Ultra o asfalto molhado não usa a textura de rugosidade (cor do asfalto aprovado
  igual; o Ultra já tinha o limitador do Forward+); MSAA na média 2x e na alta 4x (antes só a alta, 2x); folhas,
  cartões da floresta e treliça com alpha-to-coverage (bordas suaves com MSAA). `--msaa=0|2|4` para comparar.
  **Celular não medido**: MSAA 2x é o nível que a documentação do Godot considera usável em celular; se pesar, a
  qualidade baixa continua sem MSAA.
- **Fim da pista**: a estrada **continua ~1 km depois da chegada** (só desenho: a corrida termina igual, a simulação e a
  rede não mudaram) e entra na **cidade destino**: pórtico de chegada com faixa xadrez e "ゴール CHEGADA" (aceso à noite),
  avenida com postes e poças de luz, quarteirões dos dois lados (os mesmos prédios/neon da rota da cidade; no litoral só
  do lado da terra, o mar fica à direita), a avenida faz uma curva e passa por baixo de um prédio-portal, com o skyline
  da cidade atrás e chão largo até a neblina (sem borda do mundo nem vazio preto). O caminhão segue andando na avenida
  depois de cruzar a linha. Curva: litoral para a esquerda (terra), cidade e montanha para a direita. `--no-arrival` =
  fim antigo.
- **Bugs visuais corrigidos**: morro da boca do túnel da ferrovia (montanha km 1,24, ao lado do carro único) aparecia
  como um triângulo preto à noite (sem o luar do terreno); disco de chão provisório da chegada que cortava morros
  (substituído por faixas que seguem a estrada, antes de ir para o Git).
- **Polimento** (sem mexer no asfalto aprovado): sujeira acumulada no pé da mureta e desgaste leve na faixa entre o
  acostamento e a mureta (cor por vértice, sem custo).
- **Carro único**: os 3 lugares não mudaram (litoral km 1,35, cidade 0,645, montanha 1,26); conferidos nos prints.
- **Custo** (RX 580, 1920×1080, sem vsync, noite, 6 pontos = meio da rota e chegada; `tools/measure_t195.sh`; antes =
  `--msaa=0 --no-arrival`): média/Compatibility FPS 195–223 → 177–221 (−0 a −9%), chamadas +11 a +57 (o máximo na
  chegada, com a cidade destino à vista), triângulos +6 a +30%, memória de vídeo +23 a +33 MB (buffers do MSAA 2x +
  prédios da chegada); Ultra 57–72 → 54–73 FPS (no ruído). A cidade destino só é desenhada a menos de 1,7 km
  (skyline 3,2 km). Arquivos: `docs/capturas_t195/custo_antes.txt`, `custo_depois.txt` (Ultra) e `custo_depois_media.txt`.

## 2026-10-22 · T-198 · Câmeras da corrida e retrovisor (pedido do Marco)

- **Retrovisor** (escolhas do Claude, A CONFIRMAR): espelho largo no topo, no meio, logo abaixo do painel do prazo
  (144×42 no HUD de 480×270; imagem 288×84, espelhada). A câmera fica 0,4 m atrás das portas do baú, a 3 m de altura,
  olhando 35 m para trás (FOV 24° vertical ≈ 70° de largura); vê só até 260 m. **Borda acende** quando um caminhão
  chega a menos de 45 m atrás: dourada se for o rival da rota, laranja para os outros, rosa piscando a menos de ~14 m.
  Some na abertura, na contagem, nos cortes de largada/chegada e na câmera cinema. **Automático**: ligado no PC
  (média para cima) e no celular só na qualidade Alta; desligado no celular em média/baixa e em qualquer qualidade
  baixa. R / tocar no espelho grava a escolha (Ligado/Desligado) nas opções. Celular com o espelho desligado: aba
  pequena no topo (tocar liga).
- **Câmeras** (C, ícone de câmera abaixo da POSIÇÃO, botão Y do controle), na ordem do ciclo: padrão → longe → cinema
  → órbita → perto. **Padrão** = a de sempre (mesmos números). **Perto**: 7 m atrás, logo acima do baú, efeitos de
  velocidade ×1,35. **Longe**: 30 m atrás e 11,5 m de altura (vê a pista e o rival), efeitos ×0,6. **Cinema**: corta
  sozinha a cada 4,5–7 s entre tomada baixa lateral (o caminhão passa pela câmera), baixa na frente (cara do
  caminhão), teleobjetiva de longe atrás, grua subindo e tomada do rival por cima do ombro (35% das vezes quando o
  rival está a menos de 90 m); **corte automático na ultrapassagem** (câmera do lado de fora da dupla); sem tremor;
  faixas pretas (Opções > Gráficos, ligadas por padrão). **Órbita**: uma volta de 14 s com início/fim suaves, para 4 s
  atrás do caminhão (o "retorno automático") e repete. Troca de câmera com mistura de 0,8 s.
- **Sem atravessar cenário** (sem física): toda câmera nova fica entre as muretas (os trechos de 2 faixas contam),
  abaixo de 5,6 m dentro dos túneis com descida/subida suave perto das bocas e fora do baú do jogador. Não checa
  viaduto por cima nem prédio (ficam do lado de fora da mureta).
- **Memória**: a câmera usada por último em cada rota volta na próxima corrida dela; sem histórico, a última escolhida.
  Opções > Gráficos > Câmera da corrida vale para todas as rotas (zera a memória por rota).
- **Câmera de cabine: NÃO incluída.** O Marco decidiu em 2026-10-17 "primeira pessoa: descartada". Se ele quiser rever,
  é barato (mais um modo no rig + `EngineAudio.interior` já existe da T-197).
- Nada em `scripts/sim/` nem na rede: é tudo local (online também funciona, cada um com a sua câmera).
- **Custo medido** (RX 580, 1920×1080, sem vsync, noite, `tools/measure_t198.sh`, médias de 5 s; arquivo
  `docs/capturas_t198/custo.txt`). Retrovisor ligado × desligado na câmera padrão: média/Compatibility (o que o
  celular usa) litoral 197 → 191 FPS (−3%), cidade 172 → 163 (−5%, com ruído); Ultra litoral 61,5 → 59,6 (−3%),
  cidade 54,0 → 50,3 (−7%); memória de vídeo +4 a +6 MB. Câmeras (com retrovisor): perto ≈ padrão; longe −1 a −7%
  (vê mais cenário); cinema (sem retrovisor) igual ou mais rápida; órbita igual na média e −5 a −16% no Ultra (de lado
  vê muito mais cenário). **Celular não medido**: por isso o retrovisor automático fica desligado no celular em
  média/baixa.

## 2026-10-22 · T-199 · Polimento do cenário: mais detalhe, desgaste e bugs da noite (pedido do Marco)

- **Bugs da noite**: (a) placas verdes dos pórticos viravam mancha branca/ciano de perto à noite (o farol do caminhão
  + glow no Forward+/Ultra): as placas quase não recebem mais o farol (são "refletivas": brilho próprio pequeno),
  limiar do glow da noite 0,9 → 1,1, Ultra com menos bloom. (b) halos grandes das luzes: farol 3,0 → 1,6 com borda
  suave e menos reflexo especular; nível largo do glow (5) 1,0 → 0,55 na média; no Ultra nível 6 1,0 → 0,25.
  (c) **grão do asfalto à noite fora do Ultra**: a causa era a textura do asfalto importada **sem mipmap** (o
  `detect_3d` do Godot só converte no editor); mipmaps ligados em asfalto, grama, areia, concreto e folhas. A cor do
  asfalto aprovado não mudou (só some o chuvisco à distância; o Ultra escondia com o FSR2). (d) CHEGADA: letras 43%
  maiores numa placa escura em cima da viga (de dia o neon amarelo sumia no céu). (e) placa verde antiga
  (`sign_green.glb`) com "東京 TOKYO / 12 km" minúsculo: texto refeito ~2,4× maior (Blender `--only sign_green`);
  erro "det == 0" repetido no console da câmera livre (cópias escondidas com escala 0) corrigido.
- **Geometria** (só cenário, sem sim/rede): prédios com beiral, rodapé, antenas, ar-condicionado na fachada,
  varandas com guarda-corpo, escadas de incêndio, marquises das lojas e letreiros verticais; casas do litoral com
  rodapé, cobertura da porta, ar-condicionado, varanda/chaminé; Gleditsias com a copa mais cheia (cartões de folha
  duplicados, girados e mais escuros por dentro, mesma chamada de desenho); mureta com juntas e chapas a cada 9 m,
  refletores âmbar no guard-rail do litoral, marcos de km (キロポスト) a cada 100 m, telefone de emergência (非常電話)
  a cada ~1 km; pontes com viga de borda e pingadeira e tubo de drenagem nos pilares; pórticos com suportes das placas.
  Os lotes e prédios da cidade **não mudaram de lugar** (RNG próprio para os detalhes).
- **Textura/variação sem memória nova**: fachadas com escorrido de chuva a partir do topo, sujeira no pé e manchas
  (shader), cor variando por cópia nos detalhes, sombra de contato nos objetos de caixa, pichações discretas na
  mureta (夜露死苦, 爆走, BAKUSO... Label3D só até 140 m, poucas por rota).
- **Retrato do duelo**: o boneco-manequim ganhou rosto (óculos escuros, sobrancelha, nariz, boca, orelha), hachimaki
  (faixa na cabeça) e gola/mangas na camisa, desenhados em 2D por cima da arte (sem textura nova). Escolha do Claude:
  óculos escuros + hachimaki (visual de motorista de dekotora); trocar é fácil (`ui/duel_bust.gd`).
- **Custo** (RX 580, 1920×1080, noite, 6 pontos, `tools/measure_t195.sh`; `docs/capturas_t199/custo_antes.txt` e
  `custo_depois.txt`): média/Compatibility (a do celular) FPS 199–255 → 229–278 (igual ou melhor, ruído), chamadas
  +2 a +12, triângulos +1 a +5%, textura +1 MB (mipmaps), vídeo −3 a +1 MB. Ultra FPS 54–75 → 54–78 (ruído); no ponto
  da cidade (km 1,4) o Ultra contou +600 chamadas e +60% triângulos (passadas extras do Forward+), sem perder FPS.
  **Celular não medido.**
- **Não resolvido**: a poça de luz do poste da praça do pedágio (km 0) ainda estoura branca no asfalto molhado à
  noite (é luz do poste, não do caminhão); detalhes ficam pequenos na câmera da corrida porque os prédios estão a
  46 m+ da pista (regra da T-188).

## 2026-10-22 · T-202 · HUD da corrida estilo Art Truck Battle (pedido do Marco)

- **Só apresentação**: nada em `scripts/sim/` nem na rede. O HUD lê `TruckSim`/`RaceSim` (igual online e offline).
  Código em `game/scripts/ui/hud/`: contas puras (`GaugeNeedle`, `HudStatus`, `RadarModel`, `HudLayout`) e
  componentes que só desenham (`SpeedGauge`, `IndicatorStrip`, `DamageSegments`, `RouteClocks`, `RadarStrip`).
  `RaceHud` (`ui/race_hud.gd`) monta tudo e posiciona também o ícone de câmera (T-198), o retrovisor e os avisos de
  evento (`EventHud.alert_cx/alert_top/refused_at`).
- **Lugar das peças (PC 16:9)**: POSIÇÃO + ícone de câmera em cima à esquerda; retrovisor no meio em cima (subiu: os
  relógios foram para a direita); relógios + barra de progresso + destino/rival em cima à direita; radar na borda
  esquerda; velocímetro embaixo à direita com setas/lâmpadas acima e os 5 segmentos abaixo (como no original).
  **Celular**: as mesmas peças, maiores pelo DPI (`HudLayout.scale_for`: 3,4 pol / altura física, entre 1 e 1,25),
  dentro da área segura (`DisplayServer.get_display_safe_area`, só em `mobile`), e o conjunto do velocímetro fica
  entre os polegares, à esquerda do FREIO, sem cobrir nenhum botão (círculo de toque × 1,25) nem o caminhão; se não
  couber, encolhe até 0,55. Coberto por `tests/test_hud_t202.gd`.
- **Velocímetro**: escala 0–140 (= `EngineModel.MAX_SPEED`), 240° no sentido horário a partir de baixo à esquerda;
  a agulha pode passar do 140 até o pino de 150 (o vácuo dá 38,9 + 2,0 m/s ≈ 147 km/h). Agulha com mola/amortecedor
  (ω 13 rad/s, amortecimento 0,62: passa um pouco do alvo), sub-passos de 8 ms (mesmo movimento a 20 ou 240 FPS),
  tremor pequeno que cresce com o RPM e um tranco para baixo na batida (`TruckSim.jolted`). Velocidade digital
  pequena embaixo (fica vermelha no tranco, T-152), marcha no centro ("N" parado), turbo (T, ciano) e Passing (P)
  como arcos no aro, "VÁCUO" acende no mostrador, cunha âmbar = velocidade segura da curva à frente (com o aviso),
  traço vermelho = limite das obras. Luz de fundo: branca fria de dia → âmbar à noite e dentro do túnel
  (`max(1 - day_amount, túnel)`); vidro/reflexo só quando `fancy` (PC sempre; celular só na qualidade Alta).
- **Setas verdes** (como no original) no ritmo do `SignalBlink` (T-170). Lâmpadas: farol (noite/túnel), pisca-alerta,
  buzina, freio (forte = vermelho vivo; pedal = vermelho fraco). Pontos das 5 faixas embaixo (faixa fechada à frente
  = vermelho).
- **Pisca-alerta (regra nova, só visual)**: acende no HUD e no caminhão (`TruckNode.set_signal(2)`) quando o
  caminhão derrapa para fora da faixa, fica parado/abaixo de 4 m/s depois de 6 s de corrida, ou o prazo acabou.
  Não liga na contagem nem depois da chegada. A seta normal tem prioridade.
- **5 segmentos = por ÁREA** (interpretação de "5 segmentos de status por peça"): frente, lateral esquerda, lateral
  direita, traseira, carga/baú. Valor = `DamageModel.zone_health` (o mesmo da garagem: média das peças da área ou o
  sistema da área se não há peça) e `cargo_integrity` para a carga. Verde ≥ 66%, amarelo ≥ 33%, vermelho, escuro =
  destruído (0). O segmento que piora pisca 1,2 s. Mouse em cima (PC) ou toque (celular, 3 s) abre o detalhe: estado
  e %, peças inteiras X de Y, sistema por trás (motor/direção/carga) ou perda no prêmio. **Confirmar com o Marco** se
  queria uma barra por peça instalada.
- **Relógios**: 走行時間 / TEMPO DE PERCURSO (sobe) e 残り時間 / TEMPO RESTANTE (prazo; amarelo < 30 s, vermelho
  piscando < 15 s); sem prazo, só o 1º. Barra de progresso com um marcador numerado por caminhão (número = posição de
  largada): você em cima (rosa), os outros embaixo (rival dourado), para o rival colado em você não sumir.
- **Radar vertical** (esquerda, translúcido): 360 m à frente (raiz quadrada: perto ocupa mais espaço) e 60 m atrás;
  você rosa, rival dourado, outros caminhões azul-claro, carros do trânsito ciano até 220 m, acidentado vermelho
  piscando; eventos até 900 m (acima de 360 m ficam presos na borda de cima): acidente vermelho, obras laranja,
  estreitamento amarelo, trecho de 2 faixas cinza. Âmbar dentro do túnel.
- **Contador de FPS** saiu do meio (ficava atrás do aviso de evento): agora à direita do painel POSIÇÃO.
- **Capturas**: `--window=WxH` (janela sem borda maior que o monitor), `--no-touch`, `--hud-scale=`, `--safe-area=L,T,R,B`
  (unidades do HUD) e `--hud-demo` (caminhão batido + seta esquerda presa + detalhe da FRENTE aberto; só offline).
- **Não validado**: celular de verdade (DPI, área segura com entalhe real, toque no segmento com dois dedos) e custo
  no celular (o HUD é todo `_draw()`; ~6 nós novos).


## 2026-10-23 · T-204 · Abertura do duelo no ritmo do original (pedido do Marco)

- **Pedido**: tela preta com nuvens roxas no chão; os dois caminhões reais entram de cada lado e param lado a lado de frente;
  um guardião sobre cada um (Raijin e Fujin, desenho nosso); 対決 com taiko e o nome de cada piloto embaixo; um raio entre os
  dois com clarão branco curto e seguro e trovão; corte para a contagem no grid. ~8 s, pular continua, online no relógio do servidor.
- **Linha do tempo** (`DuelPlan.PHASES`, 8,0 s com a contagem): entrada 0–2,1 s (andam em velocidade constante e freiam até parar
  em 1,85 s; ar do freio) · guardiões 2,1–2,8 s (sobem de trás dos caminhões, aura girando; trovão distante) · título 2,8–3,7 s
  (対決 entra grande e assenta com o `vs_taiko_hit`; faixas entram) · raio 3,7–4,2 s (cai em 3,78 s) · arrancada 4,2–5,0 s (lente
  baixa entre os dois, eles aceleram 22 m/s² para a câmera; escurece 0,1 s e corta) · contagem 5,0–8,0 s (tomada do alinhamento
  e o corte lateral de sempre; depois da cena cheia os caminhões já estão no grid, sem a manobra de entrar na faixa).
- **Fotossensibilidade**: um único clarão branco, 0,15 s, pico 85% (não 100%), queda quadrática; o raio aparece uma vez (sem
  re-piscar); o farol não pisca mais na abertura (antes piscava a 4,5 Hz). Com **Opções > Gráficos > Reduzir clarões**
  (`Settings.fx_reduce_flash`, `[graphics] fx_reduce_flash`; depuração `--reduce-flash`): nada de tela branca, brilho violeta de
  22% que sobe e desce em 0,7 s, raio mais fraco, sem tremor de câmera e sem o chacoalhão do título; o clarão da saída do
  túnel (`RaceCinema.tunnel_flash`) cai para 25%. Testado em `test_single_short_flash_and_reduced_mode` (amostragem a 240 Hz).
- **Arte nossa** (`game/tools_dev/make_duel_art.gd` + `duel_art_kit.gd`, `duel_art_raijin.gd`, `duel_art_fujin.gd`; precisa de
  janela): figuras montadas com círculos/elipses unidos (Geometry2D), contorno de tinta, meia-lua de sombra e de luz, pinceladas
  afinando, padrões tradicionais desenhados por nós (mitsudomoe nos tambores, seigaiha na tanga do Fujin, nuvens em espiral).
  Raijin: pele vermelha, cabelo branco em chamas, chifres, anel de 8 taikos, tanga de tigre, colar com magatama. Fujin: pele
  verde, cabelo azul-escuro soprado, saco de vento creme com espirais índigo, tanga azul de ondas. Título: Noto Sans JP Black
  (OFL) com degradê amarelo→laranja→vermelho, contorno tinta + dourado e brilho escuro. Nada copiado nem traçado de obra
  existente (o biombo famoso de Sōtatsu não foi usado como base). Cores fora da paleta de pixel art (são ilustração, não sprite).
- **Estúdio** (`DuelStage`, 400 m abaixo do mundo, como antes): chão preto brilhante, luz principal de cima e de frente,
  2 luzes violeta atrás, luz do raio; o céu do estúdio é quase preto com uma faixa violeta no horizonte (o renderizador do
  celular desenha o céu mesmo com fundo de cor; por isso o céu É o fundo). A câmera recebe o Environment do estúdio
  (tonemap linear, glow) e `far` 160 m; o sol/lua da rota apaga; tudo volta no fim ou ao pular. Sem profundidade de campo.
- **Neblina** (`DuelFog`): 42 nuvens num MultiMesh (1 chamada) rentes ao chão + brilho violeta no chão; no Ultra também um
  `FogVolume` baixo (topo a 1,5 m, termina antes da lente da arrancada; com a câmera dentro dele a tela inteira ficava roxa).
- **Som**: ar do freio (`air_brake_park`), trovão distante na subida dos guardiões, `vs_taiko_hit` no título, trovão no raio
  (`duel_thunder.wav`, NOVO, sintetizado por `tools/synth_duel_audio.py`, sem créditos), motores roncando na entrada e no talo
  na arrancada. Dá para trocar o trovão pelo ElevenLabs (linha nova na seção 5 de `docs/AUDIO_ELEVENLABS.md`).
- **Online**: protocolo **9** (o `countdown_total` da cena cheia passou de 9,4 s para 8 s). Todos os movimentos são função do
  relógio da abertura (`DuelShots.truck_pose`, `studio_view`), então quem entra atrasado vê o mesmo instante; sons já passados
  não tocam (janela de 0,3 s). `net_test`: largada prevista com 40 ms de diferença (igual antes).
- **Custo** (1280x720, sem vsync, viaduto): média/Compatibility 227–322 chamadas, 183 mil triângulos, 330–377 FPS na cena
  (corrida 202 FPS); Ultra/Forward+ 214–309 chamadas, 206–220 FPS (corrida 97–116). Texturas novas: Raijin e Fujin
  1024x1280 comprimidas com mipmaps, título 1024x560 sem perda, aura 512 e névoa 256.
- **A confirmar pelo Marco**: (1) o desenho dos guardiões e qual fica com quem (Raijin = jogador); (2) 8 s contando a contagem
  (se quiser 8 s só de cena, é mudar `DuelPlan.PHASES`; o servidor acompanha); (3) as falas de provocação saíram da cena;
  (4) o pisca-pisca de farol de provocação saiu (fotossensibilidade); (5) trovão sintetizado (trocar pelo ElevenLabs?).

## 2026-10-23 — T-204: respostas do Marco sobre a abertura
- Raijin/Fujin aprovados por ora (a arte será trocada mais tarde); Raijin com o jogador, Fujin com o rival.
- 8 s contam a contagem 3-2-1. Itens da abertura antiga (área de descanso, pedágio, tomadas de detalhe, banner VS, falas, pisca de farol) **não voltam**.
- Trovão: aprovado gerar no ElevenLabs (T-206).
- Novo pedido: pedágio da pista mais real, com física e a rua se dividindo em duas (T-207).

## 2026-10-23 · T-208 · Abertura demorando para abrir e rápida demais (relato do Marco no celular)

**Causa da demora** (medida no PC imitando o celular; celular não medido): depois do clique a tela ficava parada no escuro enquanto o
jogo (1) lia a cena da corrida e todos os scripts (2,3–2,6 s), (2) montava o mundo inteiro da rota (2,2–3,0 s; a estrada sozinha 0,8 s) e
(3) compilava os shaders no 1º quadro (0,7–0,9 s com o cache; **8,6–10 s sem cache**, que é a 1ª corrida depois de instalar um APK novo).
A abertura não é a culpada (o 1º quadro custa o mesmo sem ela); ela só ficou na frente. No celular tudo isso é várias vezes mais lento.
Além disso os 3 primeiros quadros e a subida dos guardiões davam trancos de 120–150 ms (shaders do estúdio compilando no meio da cena).

**O que mudou**
- `SceneFader`: a cena nova é lida numa thread (`ResourceLoader.load_threaded_request`); para a corrida o fundo é preto com a neblina roxa
  (`ui/loading_fog.gd`) desde o clique. O menu principal pede a leitura da corrida 1 s depois de abrir (`SceneFader.prefetch`;
  `--no-prefetch` desliga): Continuar encontra a cena lida (2,3 s → 0,09 s).
- `DuelIntro`: **preparo** antes do relógio: quadro 1 = pista sob o sol (shaders do mundo), quadro 2 = estúdio com guardiões, auras, luz do
  raio, título, faixas e raio desenhados uma vez atrás do preto, depois espera 2 quadros abaixo de 70 ms (máximo 6 s). O relógio começa
  do 0 só então (`ABERTURA: preparada em N quadros` no log). Tocar durante o preparo offline pula direto para a contagem.
- Linha do tempo (`DuelPlan.PHASES`): entrada 2,6 / guardiões 1,3 / título 1,2 / **faixas 1,9 (nova)** / raio 0,9 / arrancada 1,0 = 8,9 s;
  `BOLT_AT` 7,12 s; os caminhões param em 80% da entrada (`STOP_AT`), arrancada a 16 m/s² (o nariz não passa da lente em 1 s); fade do
  preto 0,6 s; guardiões sobem em 1 s; segundo taiko mais baixo quando as faixas entram.
- Online: `Room.loading` segura a contagem até todos mandarem `c_race_loaded` (ou `Protocol.LOAD_WAIT_MAX` = 30 s; desconectado não
  conta); então o servidor manda `s_state(COUNTDOWN)` e o cliente passa a contar daquele instante (`Net.race_clock_started`). Quem já
  preparou vê "Aguardando o outro piloto...". **Protocolo 11** (10 era da T-207).
- Diagnóstico: `debug/load_clock.gd` imprime `LOAD_T208` (cada etapa do clique ao 1º quadro e picos > 50 ms dos primeiros quadros).

**Medidas** (quente/frio): relógio da cena começa 3,3 s / 7,5 s depois do clique (antes a 1ª imagem vinha em 6,4 s / 14 s, mais trancos
dentro da cena); nenhum quadro acima de 50 ms durante a cena. Arquivo: `docs/capturas_t208/medidas.txt`.

**Fica para depois**: a estrada (`RoadMesh.build`, 0,8 s) usa SurfaceTool em GDScript na rota inteira; dá para cortar bem montando os
arrays direto (estava sendo editada pela T-207, não mexi). No celular a 1ª corrida após instalar ainda vai demorar (shaders sem cache).

## 2026-10-23 · T-207 · Pedágio mais real, com física e a rua se dividindo em duas

**Simulação** (`sim/toll_plaza.gd` geometria pura, `sim/toll_contact.gd` física; igual no servidor e na predição do cliente):
- Parte da PISTA, como os trechos de 2 faixas: `RouteDef.build_track` põe a praça em `TollPlaza.DEFAULT_Z` (150 m) em toda rota;
  `Track.toll` → `TrackEvents.toll` (o setter de `Track.events` liga sempre, então `--no-events` e `events: false` mantêm a ilha).
  Nada novo no setup da rede (a rota define tudo); **protocolo 10** porque a simulação mudou (cliente antigo preveria errado).
- Fora de `TrackEvents.list`: os índices dos eventos, o HUD de avisos e o sorteio não mudam. `lane_blocked_between`, `next_block`,
  `nearest_open_lane` e `is_empty` enxergam a praça → bots, rival, trânsito, recusa de troca de faixa e empurrão lateral já desviam.
- Ao longo da pista (c = 150): funil das barreiras de c−78 a c−18 (13 m → 5,6 m, suave), zebra pintada de c−73 a c−18 (sem física),
  ilha de c−18 a c+14 (dura), funil abre de c+14 a c+74. Contato: `event` = −1 e `"event": "toll"` no evento da `RaceSim`.
- Bot (`bot_driver.gd`): `_leaving` (não avança no bloqueio enquanto o corpo ainda está na faixa fechada, mínimo 2 m/s para conseguir
  virar) e "zíper" (`ZIPPER_M` 120 m, cai 2 m/s abaixo de quem está ao lado). Vale também para acidentes/obras (antes podia encostar no
  bloqueio a 4 m/s quando ficava preso ao lado de outro caminhão até o fim). Medido: 30 sementes × 3 rotas × 2 e 4 caminhões = 0 batidas,
  0 raspadas, ninguém dentro da ilha (`tools_dev/trace_toll.gd --sweep`); tempo até passar 14,7 s (duelo, igual sem a praça) e 20,0 s
  (4 caminhões, era 15,9 s).
- Radar: ilha e ilhas de fora em verde (`RadarModel.Kind.TOLL`).

**Visual** (só apresentação, `road3d/toll_*.gd`): tudo por código a partir do MESMO `TollPlaza` (a ilha desenhada é a ilha da física).
Cobertura 18,8 × 16 m a 7 m (fachada 料金所 TOLL GATE, verso "ご利用ありがとうございました", LEDs embaixo), 6 pilares nas ilhas, 3 cabines
(a central com janela para as duas passagens; o motorista japonês senta à direita), amortecedor amarelo e preto com 2 pisca-alertas e
placa azul "passe dos dois lados", pórtico das antenas ETC, placas ETC/一般 e ETC専用 com seta verde, barreiras de concreto do funil com
refletores, cancelas que abrem quando alguém vem na passagem, pintura (zebra em V invertido, linhas contínuas, faixa verde 一般 e roxa ETC,
marcas de redução). Noite: janelas acesas com o atendente, LEDs, fachada iluminada, poças de luz branca nas passagens e UMA luz real que
acompanha o jogador embaixo da cobertura (só qualidade ≥ média). Atlas próprio `assets/textures/toll/toll_atlas.png` (arte nossa,
`tools_dev/make_toll_atlas.gd`). A câmera da corrida (todos os modos) fica abaixo de 5,6 m perto da cobertura e do pórtico
(`RaceCamRig.toll_h_max`). `--no-toll` = sem a praça (pedágio antigo, sem física); `--old-toll` = só o visual antigo.
- Armadilha: no Compatibility a `emission_texture` do StandardMaterial é ignorada (a faixa roxa ficava branca à noite): pintura
  branca e faixas coloridas em materiais separados.

**Custo** (`tools/measure_t207.sh`, noite, 1920×1080, passando pela praça): média Compatibility +4 chamadas, −600 triângulos (o .glb
antigo era mais pesado), +0,7 MB de textura, FPS 147–161 contra 159–172 sem a praça (ruído alto); Ultra igual (55–57 FPS). Arquivo
`docs/capturas_t207/custo_noite.txt`. **Celular não medido.**

**A confirmar pelo Marco**: largura da passagem (3,8 m), ilha começando 120 m depois da largada, a corrida rápida largar o jogador no meio
(ele precisa escolher um lado ou bate), cores das faixas pintadas, sem limite de velocidade.


## 2026-10-24 · T-210, passo 1 · Respostas do Marco ao catálogo de peças (seção 17 de `docs/REFERENCIA_PECAS.md`)

1. As 53 peças atuais **ficam** no save de quem comprou e saem da loja aos poucos como **"Clássicas"**; quem tem continua
   equipando. (T-211: o cartão da loja mostra "Clássica" nas peças sem raridade.)
2. Rodas, escapamento, grade, buzina, interior e adesivos: o Claude **propõe** um design novo no estilo do documento
   (cromo, neon, LED, dia/noite) e mostra em folha **antes** de modelar (T-211: `docs/capturas_t211/proposta_lacunas.png`).
3. "Caçamba" = carroceria de caminhão **basculante** (caixa aberta), design nosso. Carreta e caçamba ficam para um lote
   posterior com o modelo que o Marco trouxer (cabine e caçamba novas); **não refinar a carreta atual**.
4. Raridade: só o campo `raridade` e um campo opcional `fama mínima` nos dados, **sem travar nada** (regra fica para a fase
   de regras).
5. Troca de cor (L/R) **tem preço**: proposta de cores e preços na seção 18 do catálogo (para aprovar).
6. Murais: dragão, tigre, ondas/Fuji, guerreiro-kabuki, mulher de quimono, fênix/aves + **máscaras japonesas** (hannya,
   oni, kitsune, tengu, Noh) + carpas de reserva. Pode usar obra de domínio público **repintada**, com fonte e licença em
   `docs/CREDITOS_MURAIS.md`. **Um mural por lado** (esquerdo e direito diferentes; kanji/texto nunca espelhado).
7. Pode usar a fonte de pincel **Yuji** (OFL; registrada em `game/assets/LICENCAS.md`); usar as 9 frases sugeridas.
8. Pintura da traseira = **arte separada** (não recorte do mural).
9. Letreiro do deque = **lista de nomes prontos** (sem texto livre).
10. Ordem proposta, parando a cada lote para aprovar a folha de contato. **Primeiro lote: só deque e viseira.**
11. Carreta pode entrar agora mas vai mudar: não gastar tempo nela.
12. **Sem conflito entre peças**: todas podem ser instaladas juntas e nenhuma oculta farol, lanterna dianteira/traseira,
    placa, para-brisa, porta ou roda. Zonas protegidas em cada cabine e baú, no teste automático; peça que invade
    reprova e é corrigida no Blender. Sem aviso/bloqueio na instalação.
- Modelos de terceiros em `docs/Modelos` ("Homem machucado", "Homem", "Caminhão antigo", "Caminhão novo", "Caminhão
  vasculante", "Carreta"): **Royalty Free License (no AI)** — não alimentar esses modelos em ferramentas de IA generativa;
  só ferramentas determinísticas (Blender, scripts). Registrado em `game/assets/LICENCAS.md` e `docs/INVENTARIO_MODELOS.md`.

## 2026-10-24 · T-211 · Lote 1 da oficina (deque e viseira) e base de encaixe

- **Encaixe medido, não chutado**: `blender/scripts/build_sockets.py` mede os 18 `.glb` (cabine, teto, para-brisa, faróis,
  lanternas, portas, rodas, baú) e grava `truck/sockets/<modelo>.json` com a caixa-limite de TODOS os encaixes do catálogo
  novo e as zonas protegidas (para-brisa, faróis, lanternas da quina, setas do `TruckNode`, placas, portas, rodas, portas
  de trás do baú). O próprio script para com ERRO se duas caixas se cruzarem ou uma caixa entrar numa zona. Os `.glb` dos
  caminhões **não** foram regerados (os nós `SOCKET_*` são criados no jogo, como os `MOUNT_STACK_*`).
- Isenções declaradas (decididas pelo Claude, conferir): a placa da frente fica **em cima** do para-choque e as setas da
  frente ficam na quina dele → o para-choque novo é isento dessas 2 zonas e terá de levar a seta junto (lote da frente);
  placa de trás isenta para o para-choque de trás; rodas isentas para as calotas. A caixa do para-choque de trás ficou
  entre as lanternas de fábrica (para não cobri-las): o lote da traseira decide se as lanternas de fábrica viram nós
  `STOCK_*` trocáveis.
- **Deque**: a frente do deque fica na borda do teto plano (como nas capturas) e ele cresce para trás até 1,05 m, sem passar
  da cabine; na americana (teto de 0,4 m) ele avança sobre a testa. Altura até 0,88 m (rodada 2 da comparação: os deques
  das capturas são altos).
- **Viseira**: a altura máxima é a "testa" do Canter (0,17 m entre o vidro e o teto). A aba em V das capturas desce no meio,
  mas aqui o meio não pode descer (cobriria o para-brisa): as **pontas sobem** (rodada 3). A moldura neon (042) desce só até
  a borda do vidro (não pelas colunas, que estão na zona do para-brisa).
- **Escala** uniforme pela largura: deques 0,90–1,10, viseiras 0,90–1,06 nos 17 caminhões jogáveis (limite 0,85–1,15).
- **Cor L/R** = 4 papéis de material por peça (estrutura, painel, LED, neon) + letreiro; troca custa o preço da cor (seção 18
  do catálogo), a de fábrica é grátis; letreiro (12 nomes prontos) grátis. Perfil: `part_style` (campo novo, sem migração);
  descritor da rede leva `style` por peça; ações `set_part_color`/`set_part_sign`; **protocolo 12**.
- Letreiro aceso = material sem luz (unshaded) com o atlas; nada de emissão (no Compatibility a `emission_texture` é
  ignorada e branquearia as cores).
- **Dano sem buraco** (peças da oficina): quebrada fica no lugar, torta 7°, cromo vira aço e as luzes apagam.
- **Conflito com as Clássicas** (PRECISA DECISÃO): a coroa de faróis `roof_lights_crown` e outras peças antigas de teto
  ficam na frente do deque novo (`docs/capturas_t211/exagerado_*`). O teste só garante o catálogo novo.

## 2026-10-24 · T-214 / T-215 · Refino do deque e da viseira, peças antigas de teto, deque de 2 níveis

- **Encaixe pela lataria real, não por caixa**: o Blender mede por raios o teto e a testa de cada `.glb` (grade de 5 cm,
  `truck/sockets/<modelo>.surf.json`) e o jogo assenta cada peça (`game/scripts/truck/socket_seat.gd`): o deque inclina com
  o topo do teto (até 20°; só a parte de cima do teto conta, a testa que cai na frente não), desce até encostar no ponto
  mais alto embaixo dele e ganha um **assento** (saia fina na cor do painel) que fecha a folga do teto abaulado; a
  viseira inclina as costas junto com o para-brisa e ganha um **enchimento** na cor da peça até a testa (ou até a frente do
  deque). Os **canhões não têm mais base**: cada um desce sozinho até o teto (face chata embaixo).
- **Teste por raios** (`PartFitSeat`): a peça encosta (folga ≤ 1,5 cm), não entra mais que 3 cm, e vista de lado não
  sobra vão entre a peça e o teto (o assento cobre). Exceção declarada: na **cabine americana** (teto em cúpula, 0,4 m
  plano) a quina da frente do deque fica sobre a descida da cúpula (mais de 30 cm de queda) e conta como **beiral**,
  não como vão; lá o deque também fica menor (escala pelo fundo, ~0,70).
- **Cor das luzes separada da cor da peça** (pedido do Marco): a cor L/R continua escolhendo estrutura + painel (e a luz
  de fábrica); LEDs e neon têm grade própria de 11 cores, 3.000 ¥ por troca (proposta), voltar à de fábrica é grátis.
  Perfil `part_style` ganha `led`/`neon` (campos novos; perfil antigo sem eles = luz de fábrica, nada a migrar).
- **Peças antigas de teto saem do jogo** (pedido do Marco). Opção escolhida: **reembolso do preço cheio em ¥** e a peça
  sai do perfil (o encaixe fica vazio). Motivo: é a mais segura — ninguém perde dinheiro (nem o que pagou), o save antigo
  abre normalmente (a migração roda ao carregar e quando o servidor adota o perfil; é idempotente: rodar de novo não paga
  de novo), e não sobra peça "fantasma" que ninguém mais vê na loja. A alternativa "slot vazio sem reembolso" faria o
  jogador perder dinheiro; "manter a peça" contraria o pedido. Saíram: `roof_lights_row`, `roof_lights_crown`,
  `roof_marker_small_lamps`, `marker_crown_dx`, `antenna_decor_mount`, `roof_light_frame_halo`, `fumi_wing`,
  `andon_kanji`, `andon_ichiban_dx` (lista em `game/scripts/data/retired_parts.gd`; os `.tres` e modelos ficam no projeto
  só para o preço do reembolso e para descritores antigos). Somem também os encaixes `roof_lights`, `roof_frame`,
  `roof_ornament` e `roof_wing` da garagem. A garagem avisa uma vez quanto foi devolvido. Rivais trocaram as peças
  antigas por deques novos (chefe: `deck_led_box`; Dragão de Aço: `deck_cap_trio`). Ficam: as viseiras antigas
  (`visor_basic`, `visor_gold_lights`, `kw_visor`, não são de teto) e `andon_big_panel` (fica atrás, no painel do baú).
  A coroa de faróis levava a buzina musical 1: ela continua escolhível na seção BUZINA (grátis).
- **Deque de 2 níveis**: caixa em cima de canhões ou canhões em cima de caixa (nunca caixa+caixa ou canhão+canhão; a capa
  baixa e o deque de sobrancelhas não aguentam peça em cima, mas podem ir em cima dos canhões). A peça de cima fica no
  encaixe extra `andon_top` do perfil e é filha da de baixo (apoia no canhão mais alto ou no tampo da caixa). "Cabe" =
  conta geométrica de verdade (`StackFit`: dentro da caixa do encaixe, até a altura máxima `stack_max_y` = teto + 1,45 m e
  no máximo 4,55 m do chão, fora das zonas protegidas, apoiada), feita para todas as duplas × caminhões e guardada em
  `game/assets/vehicles/dekotora/truck/stack_fit.json` (gerar com `tools_dev/gen_stack_fit.gd`; o teste confere que está
  em dia). A garagem só lista as peças que cabem; trocar de cabine para uma onde não cabe deixa a de cima guardada, mas
  sem aparecer nem contar. **Protocolo 13** (estilo leva `led`/`neon`/`top`; ações `set_part_light`, `install_top`).
- **Para-choque traseiro**: não foi mexido na T-214/T-215 (nem no lote 1 da T-211, que só criou a caixa do encaixe dele).

## 2026-10-24 · T-216 · Canhões embaixo da caixa: à frente, com apoio visível

- Pedido do Marco: canhões direto embaixo da caixa pareciam falsos. Agora, quando os **canhões ficam embaixo e a caixa
  em cima** (`StackArrange`, `game/scripts/truck/stack_arrange.gd`), os canhões ficam **0,24 m (na escala da peça) à
  frente da caixa** — a lente aparece na frente do deque, como os canhões de luz sob a aba de um deque de verdade — e a
  caixa se apoia em dois lugares visíveis: **na frente, em cima dos canhões**; **atrás, em dois pés cromados com sapata**
  que descem até o teto (medidos na grade do teto de cada cabine). Cada canhão desce de novo até o teto no lugar novo.
- Onde a viseira fica logo embaixo da frente do teto (cabines **curta** e **JAC**: teto colado no vidro), os canhões
  avançam só o que dá sem entrar no lugar da viseira e **a caixa recua** o resto (até o fim do teto). Se a soma ficar
  abaixo de 0,10 m, a dupla "não cabe" e não aparece na garagem.
- Conta de "cabe" (`StackFit`): no arranjo, os canhões podem passar até 0,32 m da frente da caixa do encaixe do deque,
  mas nunca entrar no lugar da viseira nem nas zonas protegidas; os pés precisam chegar no teto (raio na malha real).
  Tabela refeita: **1.500 de 1.728** duplas × caminhões cabem (chata, curta, JAC, Canter: 96/96; americana: 39/96 — lá
  a caixa em cima dos canhões passou a caber e os canhões em cima de caixa continuam não cabendo).
- Canhões **em cima** de caixa não mudaram (ficam no tampo, alinhados pelas costas).

## 2026-10-26 · T-217 · Ambientação das 3 rotas na linha do original, moderna (pedido do Marco, item 10)

- **Pista contrária (decisão do Marco, pendente desde a T-189)**: fica à DIREITA (mão inglesa), nas 3 rotas inteiras, só
  visual. Corte: nossa mureta (13–13,6 m), canteiro de 2,8 m com cerca viva (tsutsuji florida em ~18% dos trechos) e
  guard-rail em W virado para a outra pista, 2 faixas de 3,5 m (16,6–27 m), mureta externa (litoral: guard-rail). Cidade:
  viaduto gêmeo com 1 m de vão entre os tabuleiros, pilares em T próprios e a barreira de som da direita passa para a
  borda de fora da outra pista. Ponte do litoral: tabuleiro gêmeo. Túneis: boca própria (túnel gêmeo). O chão afunda 0,3 m
  embaixo da faixa (sem briga com o terreno); a praia do litoral, as árvores, os postes de energia (32,4 m), os outdoors e
  os pilares do viaduto/ferrovia da direita foram empurrados para fora. As placas verdes da beira passam para a esquerda
  (onde não há placa do RoadSigns nem muro). **Carro único**: litoral e cidade foram para o lado esquerdo (a direita agora
  é a outra pista).
- **Trânsito da contrária**: posição = função do relógio da cena (para na câmera livre; online cada um vê quase o mesmo),
  uma velocidade por faixa (27 e 21,5 m/s: ninguém atravessa ninguém), ~95 veículos por rota. Até 130 m o modelo .glb; longe
  uma caixa por classe (carro, ônibus, caminhão, carreta: 1 chamada cada). Faróis e luzes âmbar dos caminhões à noite.
  Celular (média): só modelos de 2–4 superfícies; os carros por código (6–7 superfícies) e o caminhão militar só na alta/Ultra.
  **Armadilha medida**: `visible_instance_count = 0` ainda desenha UMA cópia no Compatibility (+84 mil triângulos com os 14
  modelos vazios): o nó é escondido quando não há cópia.
- **Muros de pedra 谷積み**: montanha 370–804 e 1.042–1.215 (esquerda, encostam nas bocas do túnel antigo), 1.290–1.760 e
  2.385–2.560 (direita, além da outra pista); litoral 2.175–2.390 (lado da terra). Nunca do lado da ferrovia, em túnel ou
  ponte (teste). Altura 6,5–9,5 m, inclinação 0,35, calha, drenos com cano, coroamento de concreto, grama no topo, tela verde
  nos altos; atrás o chão vira um terraço (o terreno sobe com ele).
- **Túneis**: boca gêmea, portal de concreto claro só em volta dos arcos com "capuz" de 1,8 m, muros de ala de pedra, morro
  inclinado com o shader do terreno (antes uma parede reta), ventiladores de jato a cada 110 m, caixas vermelhas (extintor) e
  verdes (telefone), lâmpadas laranja na boca gêmea, brilho branco na saída visto de dentro. **Adaptação de exposição só no
  PC (Forward+)**: entrando de dia a imagem escurece e abre em ~1,3 s; saindo estoura e volta em ~0,5 s; de noite o efeito é
  ao contrário e fraco; "Reduzir clarões" limita o pico. Celular: continua o clarão antigo.
- **Postes**: o de braço curvo longo (`lamp_arc`) vira o padrão no chão do litoral e da montanha, atrás da mureta; no
  canteiro, o duplo (um braço para cada pista). Viaduto e pontes seguem com o da Ponte A; o pedágio com o antigo.
- **Danchi**: 18 blocos de 5 andares (varandas com roupa no varal, ar-condicionado, janelas que acendem à noite, antenas,
  "N号棟" na empena) e 13 prediozinhos com loja, entre o viaduto e a ferrovia, na cidade.
- **Floresta e neblina**: floresta das encostas 2–4× mais densa conforme a qualidade, 3 cartões por árvore, tom por árvore,
  mais escura embaixo e longe; ~44 lençóis de neblina nos vales da montanha (média para cima).
- **Identidade**: litoral = farol de 30 m numa ilhota (facho girando à noite), porto com contêineres, armazém, carretas e
  trabalhadores, banhistas de dia; montanha = cachoeira de ~30 m descendo um paredão de rocha ao lado do muro (poço, respingo
  e um filete que cai pelo muro até a calha), obra com basculantes, ponte pênsil vermelha num vale ao longe; cidade = danchi
  + neon (já existia).
- **Placas**: azuis com texto real (国道1号 com as cidades da rota e setas, 非常駐車帯, ハイウェイラジオ 1620kHz) e as costas
  cinza dos pórticos da outra pista.
- **Modelos de docs/Modelos usados agora**: Caminhão novo, Caminhão vasculante (logotipo apagado), Carreta, Caminhão antigo
  (Tatra), Homem (pose parada), Homem machucado (braços abaixados por script), Outra ponte. Não usados: ver
  `docs/BIBLIOTECA_CENARIO.md` seção 6.
- **Escolhas do Claude a confirmar**: lugar de cada muro, do farol, do porto, da cachoeira, da obra; 2 faixas na contrária
  (a nossa tem 3); tsutsuji florida; densidade do trânsito contrário; lâmpada de sódio (laranja) nos postes novos.
- **Custo** (freecam, Compatibility/média, 1280x720, mesma pose): litoral reta +31 chamadas e +36 mil triângulos
  (173→204, 128→164 mil); montanha +27 chamadas e +23 mil. Medida completa (`tools/measure_t217.sh 3000 day`, 6 pontos,
  média de 2 amostras, 1280x720, PC): FPS 196 → 180, chamadas 522 → 572, triângulos 286 → 340 mil
  (`docs/capturas_t217/custo_antes.txt` e `custo_depois.txt`). Celular não medido.

## 2026-10-26 · T-218 · Caminhões de homenagem ao Art Truck Battle (pedido do Marco, item 11) — PROPOSTA, Marco confere

- **5 modelos novos, feitos do zero por código** (`blender/scripts/build_t218_trucks.py`, `truck3d/t218_cab.py`,
  `truck3d/t218_bodies.py`); os prints do Marco serviram só de referência de silhueta, nada foi extraído do jogo original.
  | id | Nome na garagem | Cabine (fixa) | Carroceria |
  | --- | --- | --- | --- |
  | `alubox` | Baú de alumínio | `flat_wide` "Plana larga": grade preta larga com faixa cromada, 4 faróis retangulares embutidos, para-choque cromado largo, cinza-claro | baú de alumínio liso 8,2 m, teto 3,45 m (mais alto que a cabine, como no print), porta lateral, traseira de 2 folhas com 4 barras de trava; sem mural, sem escapamentos altos |
  | `tarp` | Lona verde | `flat_quad` "Plana de 4 faróis": grade cromada grande, 4 faróis redondos, azul-marinho | plataforma com guardas de alumínio, faixa branca com o nome da empresa **銀河運輸** (fictícia, "Ginga Unyu"), cabeceira cromada perfurada, lona verde-azulada esticada sobre 6 arcos com cordas cruzadas |
  | `pinkbox` | Baú rosa da gueixa | `flat_wide`, rosa | baú rosa com o **mural grande nosso** (gueixa, grande onda, Fuji, sol nascente, sakura) e neons com mapa de emissão próprio; decoração V7 completa (andons, fileiras de luzes) |
  | `tanker` | Tanque cromado | `flat_wide`, branca | tanque elíptico cromado (tampos abaulados, 5 cintas), passarela, corrimão, 3 bocas de visita, escada traseira, caixa de válvulas, porta-mangueiras |
  | `dump` | Caçamba | `flat_quad`, vermelha | caçamba basculante de inox com nervuras, parede da frente alta + protetor de cabine cromado, tampa traseira com moldura e frisos polidos, braços da tampa, estrutura traseira polida, cilindro hidráulico; **protetores perfurados cromados** nos 2 escapamentos verticais |
- **Marcas e textos fictícios**: marca da cabine **HAYATE** (emblema em relevo na grade), empresa **銀河運輸**; nenhum nome de
  marca real em modelo, textura, catálogo, i18n ou arquivo (teste `test_homage_t218.gd` confere os nós). Kanji nunca espelhado
  (texto 3D girado por lado). Mural sem texto.
- **Mesmas regras do jogo**: chassi, rodas (rodado duplo, 2 eixos), pontos de montagem, encaixes medidos (deque, viseira,
  retrovisor, para-choques...), dano das peças, pintura tingível da cabine (`paint_white_panel`), mural (o do baú rosa é do
  modelo: `BodyDef.mural`, sem tingir pela cor do rival). Encaixe: **713/713** peças do lote 1 cabem (`docs/REPORT_ENCAIXE.md`);
  deque de 2 níveis: **62 de 96 duplas** (como a americana: as duplas "caixa embaixo + canhões em cima" não cabem porque os
  canhões avançariam para o lugar da viseira; a garagem só oferece as que cabem).
- **Teto da cabine nova a 3,10 m** (a chata tem 3,175): com 3,32 m o deque de 2 níveis passava do limite de 4,55 m. A
  cabine ficou um pouco mais baixa que a do jogo original; em troca o baú de alumínio fica mais alto que ela, como no print.
- **3 LODs** (só nos modelos novos): LOD0 = o .glb de sempre até 45 m da câmera; LOD1 (~22%) até 120 m; LOD2 (~5%) dali em
  diante (`TruckNode.LOD_RANGES`, arquivos em `truck/lod/`). Peças compradas ficam sempre visíveis.
- **Compra na garagem (proposta)**: os modelos antigos continuam de graça; os novos têm preço e Fama (`BodyDef.price`,
  `fame_required`) e, ao comprar, o caminhão é pintado na cor de fábrica (`default_paint`). Ação de rede `buy_body`.
- **Carga**: baús = fechados; lona e caçamba = abertas (granel); **tanque = tipo novo `tank`** e carga nova **Combustível
  (diesel)** que só ele leva (8–14 t, pagamento ×1,2, pesada). O tanque também leva carga comum.
- **Rivais**: Trovão Rosa (litoral) = baú rosa, Lua Cromada (montanha) = tanque, Dragão de Aço (cidade) = caçamba; o chefe e
  os bots da corrida rápida sorteiam a cada corrida entre todos os modelos (`BodyDef.BOT_POOL`); online, os bots recebem um
  modelo sorteado pela semente da sala. **Protocolo 14.**
- Números de preço/massa/agilidade em `docs/BALANCEAMENTO.md` (seção T-218) — **proposta para o Marco testar**.
- **Medição do rival novo (T-224, 2026-10-26, PC, janela 1280x720, Compatibility, `--quality=1 --time=night`, litoral `kanto_1_coast`,
  3000 quadros, `--fps-log`)**. Rival = Trovão Rosa (`pinkbox`) × rival antigo (`base`). Ruído alto: a janela ficou entre 7 e 75 FPS
  (aquecimento de shaders, e o monitor limita a ~75). Chamadas de desenho são o número firme:
  | Rival | Chamadas (mediana de todos os períodos de 5 s) | Chamadas (últimos 5 períodos) | FPS médio, últimos 5 períodos | FPS médio, todos |
  | --- | --- | --- | --- | --- |
  | `pinkbox` | 641 (mín. 424, máx. 665) | 640 | 58,7 | 30,6 (mediana 15,3) |
  | `base` | 673 (mín. 663, máx. 682) | 673 | 55,5 | 20,5 (mediana 12,5) |
  Leitura: o baú rosa (rival novo) deu ~30 chamadas a menos que o rival antigo; FPS igual dentro do ruído. A medida no
  celular continua pendente (o APK de teste é do protocolo 14).

## 2026-10-26 · T-219 · Sentir o peso do caminhão (pedido do Marco, item 15) — PROPOSTA, Marco testa e ajusta

- **Um arquivo só para ajustar**: `game/data/feel/truck_feel.tres` (classe `TruckFeel`, `scripts/data/truck_feel.gd`; cada
  campo tem a explicação em português). Dois grupos: **simulação** (`sim_*`, vale para jogador, bots, servidor e predição;
  mudou = APK novo e protocolo) e **visual/som/vibração** (só o aparelho, pode mudar à vontade). Os números de antes ficam em
  `TruckFeel.legacy()` (comparação e testes).
- **Simulação (inércia)** — proposta, ver `BALANCEAMENTO.md` seção T-219: tração na arrancada 32 → 29 kN, corte na troca de
  marcha 0,35 → 0,45 s, inércia lateral 3,2 → 2,6/s, ganho da faixa 1,9 → 1,7/s (o fim da troca "arrasta" mais), a massa entra
  na troca de faixa (`(12 t / massa de inércia)^0,4`, teto 1,05 para os leves), **carga acima de 4 t pesa ×1,25** e **peças e
  motor pesam ×1,5** só na inércia (aceleração e troca de faixa). Colisão, aderência na curva e dano continuam com a massa real.
  Resultado: caminhão padrão 0–100 km/h 22,6 → 23,7 s e troca de faixa (90%) 1,00 → 1,13 s; baú cheio de 12 t 38,4 → 43,5 s
  e 1,17 → 1,67 s. Corridas dos bots +2 a +4 s no litoral/viaduto (prazos não mudaram; ver PRECISA DECISÃO na T-219).
- **Bot preso atrás de um lento (correção)**: com a aceleração mais lenta o bot difícil podia ficar 45 s seguindo um ônibus
  exatamente na borda do horizonte de visão (o obstáculo "piscava", o relógio de "preso" zerava e ele nunca ultrapassava).
  Agora o relógio continua com o lento até 25% mais longe (`BotDriver.blocked_hysteresis`); a velocidade segue a regra antiga.
- **Visual (só o aparelho)**: o baú balança como mola com amortecedor (`truck/truck_motion.gd`): **inclina para fora** na troca de
  faixa e nas curvas, com atraso e balanço de volta (antes: inclinava para DENTRO da troca, sem mola); **cabeceio** (acelerando
  o nariz sobe, freando afunda, batida de frente mergulha); **suspensão** comprime nas baixadas, estica nos topos e dá um tranco
  em cada **emenda de dilatação** (a cada 32 m no viaduto da cidade e nas pontes) com o "ta-dum" no som. As rodas ficam no chão
  (só a cabine, o baú e as peças inclinam).
- **Câmera**: segue com mais atraso (14 → 8/s), FOV abre 0,45°/m/s com teto de 20°, tremor leve a partir de 95 km/h (antes 100),
  tremor da batida 0,25 → 0,32 m, **congelamento de 75 ms** nas batidas do jogador a partir de 9 m/s: offline a corrida para;
  **online só a câmera para** (a simulação é do servidor).
- **Batidas**: além de faíscas, pedaços e fumaça (T-141), fumaça de pneu por 0,9 s depois da batida, poeira de terra no
  acostamento, pancada grave somada ao som da batida, vibração do celular centralizada (`input/haptics.gd`).
- **Som**: vento +2 dB, vibração da carroceria que cresce com a velocidade, rangido da estrutura ao frear forte (e no balanço
  grande). Sons **procedurais** (`python tools/synth_feel_audio.py`); versão ElevenLabs só se o Marco aprovar (lista em
  `docs/AUDIO_ELEVENLABS.md` seção 10). O motor (T-220) não foi mexido.
- **Opções novas**: Controles > "Vibração do celular" (liga/desliga) e Gráficos > "Reduzir tremor da câmera" (tremores ×0,25 e
  sem congelamento). `--reduce-shake` força sem gravar.
- **Protocolo 15** (a simulação mudou). Vídeos e tiras antes/depois em `docs/capturas_t219/`.

## 2026-10-26 · T-220 · Som do motor "de verdade" (pedido do Marco, item 16)

- **O que o jogo usava**: desde a T-197 o padrão já NÃO são os loops do ElevenLabs, e sim loops sintetizados
  (`syn_<voz>_<on|off>_<rpm>.wav`, `tools/synth_truck_audio.py`). Os do ElevenLabs só tocam com `--engine-sound=old`.
- **Análise objetiva** (`tools/audio_t220_analyze.py`, numpy; tabela em `docs/audio_t220/analise.txt`, gráficos
  `docs/audio_t220/espectro_*.png`). Diesel 6 cil. 4 tempos: ignição = rpm/20 Hz (lenta 35 Hz, 2400 rpm 120 Hz).
  - ElevenLabs (22 loops): **todos ERRADOS**. A fundamental que o jogador ouve fica entre 27 e 77 Hz em qualquer giro
    (6 cil. padrão: 27 → 37 → 43 → 50 Hz da lenta ao alto, deveria ser 35 → 61 → 88 → 116 Hz); vários mudam de tom
    dentro do arquivo (até 13 semitons) ou nem têm ritmo de ignição claro. Na rampa gravada, o som "segue o motor" em 0%.
  - T-197 (som atual): 6 cil. padrão **10 de 10 CERTOS** (fundamental exata). Preparado: 8 de 10 (as 2 lentas medem
    outra frequência). V8: o período mais forte é o do giro (metade/terço da ignição), por causa do ronco irregular
    das bancadas — de propósito, rever no passo 5. 4 cil.: 8 de 10 (lentas sem ritmo claro).
  - Por que o atual ainda soa sintético (hipótese medida, não ouvida): **toda explosão é igual** (periodicidade
    0,71 na faixa do celular; o sintetizador novo fica em 0,56), o arquivo repete a cada 1,6 s, o tom vem de esticar o
    loop (±20%, as ressonâncias andam junto) e 57% da energia está abaixo de 300 Hz (o celular quase não toca).
- **Sintetizador procedural** (reserva e para comparar): `game/scripts/audio/diesel_synth.gd` (excitação em GDScript:
  pulso de cada explosão no tempo real do cilindro, estalo da válvula, rajada de gás, batida do injetor, ruído do
  fluxo, diferença fixa entre cilindros + variação a cada explosão + atraso aleatório, oscilação lenta do governador,
  falhas com o motor danificado) e `engine_synth_voice.gd` (AudioStreamGenerator + barramento `EngineSynth`: passa-alta,
  EQ do escapamento (21 bandas no PC, 10 no leve), abafador que abre com o giro, aspereza, eco do cano (só PC)).
  Números da voz em `game/data/audio/voice_i6.tres` (`EngineVoiceDef`: cilindros, tempos, ordem de ignição,
  irregularidade, ressonâncias). **Só o 6 cil. padrão**; preparado/V8/Canter continuam nos loops até o Marco aprovar
  (é só criar `voice_i6t.tres`, `voice_v8.tres`, `voice_i4.tres`).
- **Modos** (`EngineSoundMode`): `loops` (T-197; gravações reais `rec_*` entram sozinhas quando os 10 arquivos de uma
  voz existirem), `synth` (sintetizador no lugar dos loops ON/OFF; turbo, freio-motor, estalos e chacoalho continuam
  loops) e `mix` (sintetizador abaixo de 300 Hz + loops só nos médios/agudos, barramento `EngineLoopsHP`). Prioridade:
  `-- --engine-sound=loops|synth|mix` > Opções > Áudio > Som do motor > `game/data/audio/engine_audio.tres`
  (`mode` no PC, `mode_mobile` no celular). Rivais e outros caminhões ficam sempre nos loops (custo).
  **Padrão continua `loops`** (nada muda para quem não mexer na opção) até o Marco ouvir e escolher.
- **Custo medido** (RX 580/PC, corrida no litoral, `--synth-log`): 0,14–0,17 ms por quadro a 22 kHz; versão leve
  (11 kHz, 10 bandas, sem eco; automática no celular) 0,08–0,12 ms; picos até 1,8 ms quando o jogo trava e o buffer
  esvazia. Banco de ensaio sem tela: 11,4 ms por segundo de áudio (PC) e 5,1 ms (leve). **Celular não medido**
  (estimativa 4–6× o PC = 0,4–0,6 ms por quadro na versão leve); `--synth-log` imprime `SYNTH_CPU` no logcat.
- **Gravações reais** (passo 4): lista em `docs/AUDIO_FONTES.md` (só CC0 conferida na página). Ferramenta
  `tools/cut_loops.py` (mede o RPM pela fundamental, escolhe o trecho estável, ajusta ao ponto de RPM do jogo,
  emenda sem clique por correlação + cruzamento + passagem por zero, confere o resultado). Testada com os loops atuais.
- Nada mudou na simulação nem na rede (o áudio só lê o estado). O servidor sem tela não cria som.


## 2026-10-26 · Marco aprova T-214 a T-220 ("aprovo tudo, está tudo excelente")

- Tudo o que estava como **proposta** fica como está no código hoje:
  - T-214/T-215/T-216: deque, viseira, cores de LED/neon, empilhamento e canhões à frente.
  - T-217: lugares de muros, farol, porto, cachoeira e obra; 2 faixas na contrária; flores na cerca viva; densidade do trânsito contrário; lâmpada laranja nos postes novos; carros únicos do lado esquerdo.
  - T-218: preços/Fama dos 5 caminhões de homenagem; comprar repinta na cor de fábrica; rivais fixos por rota; cabines novas só no próprio caminhão; marca HAYATE e empresa 銀河運輸.
  - T-219: números do `truck_feel.tres`; prazos das rotas **mantidos** (sem os +3 s).
  - T-220: estrutura do som aprovada; o padrão continua `loops` até o Marco escolher outro na cena de teste/Opções.
- Próximo: continuar as peças pela ordem da seção 16.2 de `docs/REFERENCIA_PECAS.md`, um lote por vez (T-231 a T-234), sem esperar aprovação entre lotes, salvo decisão que mude o design.

## 2026-10-26 · T-231 · Oficina lote 2: traseira, foguete e contorno do baú (seção 16.2, etapa 3)

- **Lanternas de fábrica: NÃO viraram nós `STOCK_*`** (decisão do Claude, a opção mais limpa; Marco confere). O para-choque
  traseiro novo vai **atrás de tudo o que fica embaixo do baú** (medido nos `.glb`: z de trás do para-choque/lanternas de
  fábrica + 1 cm), na **largura do baú**, com topo a 0,93 m (as setas de trás começam em 0,95 m) e **traz lanternas
  próprias** (material `lamp_tail`: acendem à noite, vermelho-escuro de dia, não piscam com o padrão das luzinhas) e a
  **caixa da placa** (a placa de trás do caminhão vai para ela, `TruckPlateSpots._rear_holder`). Assim ele substitui o
  para-choque e as lanternas de fábrica de baixo **sem regerar os 23 `.glb`** e sem buraco quando a peça é retirada (a de
  fábrica continua lá atrás). Zona protegida `rear_lamp_*` passa a ser isenta para `rear_bumper` (como a seta da frente é
  isenta para o para-choque da frente). As lanternas verticais do baú (colunas âmbar/vermelha/branca) e as setas continuam
  livres. Antes a caixa do encaixe tinha 1,5 m (e só 8 cm no Canter e 3 cm no tanque: as lanternas de fábrica deles
  são uma barra larga) — agora 2,3–2,6 m em todos.
- **Foguete**: uma faixa por borda do teto do baú, medida por raios: por dentro do contorno de LED do teto e por fora do
  andon de fábrica do teto (0,13–0,34 m de largura, 4,5–10,5 m de comprimento). A peça vem em 3 grupos (ponta de trás,
  módulo de 1 m, ponta da frente) e o jogo repete o módulo até o comprimento (`StripFit`, fit "stretch"); a seção encolhe
  até 0,70 onde a faixa é estreita, nunca cresce. Um par por compra (lado esquerdo espelhado).
- **Contorno de LED**: 3 encaixes (direita, esquerda, teto). As faixas são **medidas por raios** em cada caminhão: da
  quina para dentro, a primeira linha onde a lataria está no plano da face, sem nada saliente nem lanterna de fábrica a
  menos de 1,2 cm (as fileiras de luzinhas de fábrica ficam livres). O jogo repete um módulo de 0,30 m (trilho + traço de
  LED) ao longo de cada trecho, numa malha por material.
- **Só baú fechado**: foguete e contorno não existem na graneleira, lona, tanque e caçamba; lá a peça comprada fica
  guardada (não aparece, não pesa, não conta destaque) e a garagem avisa ("Só para baú fechado").
- **Dano sem buraco**: quebrada fica no lugar; o foguete só tomba 5° de lado (sem levantar a ponta de 8 m), o contorno não
  inclina (o nó dele fica na origem do caminhão); luzes apagam (inclusive as lanternas `lamp_tail`) e cromo vira aço.
- **Escada (lote futuro)**: a caixa do encaixe `ladder_*` foi empurrada para fora do contorno de LED da lateral.
- **Bots e rivais**: bots sorteiam um para-choque traseiro novo (e, em 1 de 3, um foguete) pela semente — mesmo resultado
  no servidor e nos clientes; rivais com peças novas (tabela em `BALANCEAMENTO.md`). **Protocolo 16.**
- Preços, pesos e destaque: os do catálogo, como proposta (`BALANCEAMENTO.md`, seção T-231).
- **Custo medido no PC (T-235, 2026-10-26, noite, `kanto_3_mountain`, rival da rota `boss_kanto` com rb_grand_panel,
  rocket_frame e os 3 contornos; modo médio, 1280x720, sem vsync, `--fps-log --quality=1 --life=off`, autoplay,
  semente 7, 3000 quadros):** início km 330: FPS médio por trecho do log 114 → 127 → 125 → 124, chamadas de desenho
  556–637 (pico no período 588–678), 258–336 mil triângulos; 4 picos de 63 a 147 ms (t=14–23 s). Início km 1060: FPS
  121 → 129 → 134 → 136, chamadas 621–636 (pico 642–674), 345–364 mil triângulos, sem picos. **Comparação com o commit
  anterior à T-231 (e989260): NÃO medida.** O worktree dele caiu com falha de segmentação no `--import` (26 s);
  pendente, se o Marco quiser o número exato do custo só das peças novas.

## 2026-10-26 · T-232 · Oficina lote 3: murais, pintura da traseira e pintura do teto (seção 16.2, etapa 4)

- **33 pinturas**: 12 murais (cada um com **desenho diferente em cada lado**), 12 traseiras "focadas no rosto" (arte
  separada do mural, decisão 8) e 9 tetos com as frases da decisão 7. Lista, preços e destaque em `BALANCEAMENTO.md`
  (seção T-232, **proposta**); créditos em `docs/CREDITOS_MURAIS.md`.
- **Arte 100% por código, sem pixel de terceiros** (decisão do Claude, Marco confere): o Marco permitiu obra de domínio
  público repintada, mas nenhuma imagem foi usada — as obras (Hokusai JP1847, tigres de Ganku etc.) foram só referência de
  tipo/composição. Motivo: o estilo vetorial de aerógrafo do mural da gueixa (T-218, aprovado) fica coerente no jogo, tudo
  se regera do repositório (`blender -b --factory-startup -P blender/scripts/build_t232_paint.py`, bytes idênticos a cada
  rodada) e a licença fica a mais limpa possível. Biblioteca nova: `blender/scripts/lib/paint2d.py` (formas por distância,
  tubos de raio variável com coordenadas ao longo do corpo, degradês, contorno, neon, PNG sem Pillow) + `lib/t232_*.py`.
- **Kanji**: fonte de pincel Yuji Syuku (OFL, já registrada) em vetor (o Blender converte cada caractere em triângulos e o
  numpy desenha). Cada caractere é conferido na tabela `cmap` da fonte (`lib/font_cmap.py`): o Blender desenha um glifo
  reserva sem avisar quando falta o caractere, então a conferência pela fonte é que impede o tofu. 75 caracteres, todos ok.
- **Um mural por lado = uma compra traz os 2 lados** (no encaixe `mural` de sempre, junto dos murais Clássicos). Escolha
  do Claude: misturar murais diferentes em cada lado (ex.: dragão à direita, tigre à esquerda) ficou de fora — mudaria o
  perfil e a loja; dá para fazer depois se o Marco quiser.
- **Como a pintura entra no caminhão**: um quadrado com a arte num **retângulo medido por raios** no plano real de cada
  face (`blender/scripts/lib/paint_measure.py`, gravado em `truck/sockets/*.json` como `rect`), 5 mm para fora, por dentro
  do contorno de LED. O que sai da lataria (trilhos, montantes, luzinhas, ferragens e travas das portas, escada, contorno,
  foguete) fica NA FRENTE da pintura. Luzinha rente à face é evitada (a borda do retângulo recua). Os `.glb` não foram
  regerados. Retângulo com u × v = normal: **a arte nunca sai espelhada** (kanji legível nos dois lados, atrás e no teto).
- **Proporção**: cada baú tem a sua (lateral de 2,6:1 no Canter a 6,1:1 no longo curta). A arte estica no máximo
  0,8–1,25× e o resto é cortado nas bordas (que a arte deixa livres). Teto: 2 artes por frase (comprida 1:4 e curta 1:2).
- **Traseira** = tinta na própria porta: isenta só da zona `rear_doors` (nada mais); a fresta das portas é pintada na arte.
  Kanji no alto (embaixo, nas quinas, ficam as colunas de lanternas de fábrica). Nos baús médios a escada de fábrica da
  porta direita passa na frente do kanji da direita (é geometria do baú).
- **Teto**: frase na vertical ao longo do teto, com o alto das letras para a frente do caminhão (a câmera da corrida, atrás
  e acima, lê de pé).
- **Baú rosa (T-218)**: o mural comprado **substitui** o da gueixa (fica por cima); tirando a peça, a gueixa volta. O rival
  Trovão Rosa continua com a gueixa (ganhou só traseira e teto).
- **Carroceria aberta** (graneleira, lona, tanque, caçamba): as faces não existem; a pintura comprada fica guardada (não
  aparece nem conta) e a garagem avisa, como o foguete da T-231.
- **Noite**: mesma técnica do mural da gueixa (emissão pronta por arte + `MuralGlow`, força pela hora do dia/túnel).
  Conferido nos dois renderizadores: **Compatibility (celular) acende** igual ao Forward+ (`docs/capturas_t232/*_noite.png`).
- **Dano**: pintura não amassa, não entorta nem cai (o nó ignora `dent`/`broken`); continua a regra de riscar (perfil).
- **Custo**: +1 chamada de desenho por face pintada (até +4 por caminhão: medido 100 → 104 no Forward+ e no
  Compatibility), +8 triângulos; material compartilhado por arte. Memória/APK (ETC2): murais 1536×384 (+ emissão 384×96)
  **10,0 MB**, traseiras 640×512 **3,3 MB**, tetos 256×1024 e 256×512 **3,0 MB** = **~16 MB a mais no APK**. Em 2048×512
  os murais custavam 17,8 MB; ficou 1536×384 (a garagem de perto fica um pouco mais suave). Só as pinturas instaladas nos
  caminhões da corrida ficam na memória de vídeo.
- **Bots e rivais** com pinturas sorteadas pela semente (mesmo resultado no servidor e nos clientes); **protocolo 17**.
- **Observação (Clássicas)**: o ornamento lateral Clássico `side_ornament_wave` fica por cima do mural novo (já era um
  conflito Clássica × peça nova conhecido desde a T-211; não foi mexido).

## 2026-10-26 · Pedidos novos do Marco (T-239 a T-242)

- Muda a decisão 4 da T-218: as cabines dos 5 caminhões de homenagem **passam a ser trocáveis** pelo jogador (T-240).
- Muda a decisão 1 da T-231: as luzes da porta traseira do baú **saem**; ficam só as do para-choque (T-239).
- Ao frear, **todas** as luzes do caminhão ficam vermelhas; as setas acendem em cima da lanterna certa (T-239).
- Foguetes um pouco maiores em altura e largura (T-240).
- Botão para olhar para trás, esquerda e direita (T-241).
- Murais podem usar **imagens prontas sem direito autoral** (domínio público/CC0), baixadas pelo Marco ou pelo Claude (T-242).
- Ordem: terminar a T-233, depois T-239 → T-242, depois seguir com a T-234.

## 2026-10-26 · T-233 · Oficina lote 4: para-choque da frente, retrovisor, escada e saias (seção 16.2, etapa 6)

- **28 peças**: 11 para-choques da frente, 6 hastes de retrovisor, 3 escadas e 8 saias (catálogo da T-210, seções 3, 5,
  8 e 9). **Viseira: nada a fazer** — a T-211 já entregou as 14 viseiras do catálogo (as "4 bases" são só a forma; os
  desenhos de neon por cima são as 14 peças). Números = proposta do catálogo (`BALANCEAMENTO.md`, seção T-233).
- **Encaixe medido nos .glb** (`truck_measure.front_side`, `socket_rules`), sem regerar os caminhões:
  - **Para-choque da frente**: encosta na FRENTE do nariz de fábrica (raios de frente) e o cobre, entre 0,16 m do chão e
    3 cm abaixo do farol/lanterna mais baixo, até 0,62 m à frente e 0,15 m além da cabine de cada lado. A peça tem 3
    faixas; só a do meio (chapa e faixas) estica/encolhe (`FrameFit`, fit "bumper"): onde o farol é baixo (Canter,
    cabines HAYATE: 0,34–0,37 m livres) a peça encolhe sem deformar lâmpadas nem a caixa da placa; onde é alto (chata,
    0,89 m) ela cresce até 0,55 m para cobrir o para-choque de fábrica. **A seta da frente vai junto** (pontos
    SIGNAL_L/R da peça: a seta do caminhão pisca ali) e **a placa vai para a caixa da placa** da peça (como atrás, T-231).
  - **Retrovisor** (decisão do Claude, Marco confere): **no máximo 0,50 m para fora da lateral da cabine** (a largura
    total fica na ordem da dos espelhos de fábrica, até ~3,3 m; nada "de ônibus") e 0,60 m à frente da cabine, entre a
    borda de baixo do vidro − 0,25 m e a de cima + 0,20 m, sempre na frente da porta. A altura da haste segue o vidro de
    cada cabine. **O espelho de fábrica some** quando a haste está montada (o jogo esconde só os triângulos dentro da
    caixa medida do espelho, `hide`; tirando a peça ele volta); cada haste traz o espelho dela. Não atrapalha a câmera
    do retrovisor do jogo (T-198: fica atrás do baú) e não existe câmera de cabine (decisão de 2026-10-17).
  - **Escada**: na lateral do baú logo atrás da quina da frente e dos escapamentos altos, encostada por fora do
    contorno de LED (até 0,16 m), do fundo ao topo do baú; o degrau se repete pela altura. Só baú fechado.
  - **Saias**: embaixo do baú, entre a roda da frente e a primeira de trás, **só nos trechos livres** medidos por raios:
    o tanque de combustível e a bateria de fábrica saem 0,1 m para fora do baú, então a saia para antes deles e volta
    depois (2 pedaços na maioria; 1 no baú leve e no Canter). Assim saia, tanque, escapamento, rodas e contorno convivem.
    Passa no máximo 3 cm da lateral do baú. Servem em todos os caminhões (inclusive os abertos).
- **Dano sem buraco**: quebrada fica no lugar, torta (2–9° conforme a peça), luzes apagadas, cromo vira aço.
- **Luzes à noite**: lâmpadas âmbar (`lamp_amber`), LED e neon da cor L/R pela mesma técnica dos lotes anteriores
  (material de luz animado; funciona no Compatibility).
- **Bots e rivais**: bots sorteiam para-choque da frente (1 em 5 fica com o básico), saia em 1 de 2 e retrovisor em 1
  de 3, pela semente; rivais com peças novas. **Protocolo 18.**
- **Conflitos com Clássicas** (conhecidos, não mexidos): `fb_*` Clássicos, `front_lip`, `aux_lights`, `skirt_*` Clássicas
  e `side_box` ocupam lugares parecidos; o teste só garante o catálogo novo.
- Complemento do Marco para a T-242: as imagens prontas mantêm o **efeito de luz noturno** dos murais da T-232, mas só em **pontos escolhidos** (olho do animal, lua, sol, chamas…), não na imagem inteira. Fazemos à mão uma máscara de emissão para cada imagem.
- **Custo medido no PC (T-244, 2026-10-26, noite, `kanto_3_mountain`, rival chefe da rota `boss_kanto`; modo médio,
  1280x720, sem vsync, `--fps-log --quality=1 --life=off`, autoplay, semente 7, 3000 quadros: as mesmas flags da T-235;
  cópia limpa do commit 1276aa1, protocolo 18 = T-232 + T-233 + T-241; o APK de teste é desse commit):**
  início km 330: FPS médio por trecho do log 127 → 144 → 144 → 143 (primeira leitura 127); chamadas 622–675 (pico
  638–748), 297–341 mil triângulos; 5 picos de 67 a 137 ms (t=4–21 s). Início km 1060: FPS 140 → 150 → 137 → 152;
  chamadas 662–718 (pico 714–731), 361–429 mil triângulos, sem picos.
- **Comparação com a T-235 (estado da T-231, protocolo 16, mesmos parâmetros):** chamadas de desenho +40 a +80 por
  quadro (≈ +6 a +12%) e triângulos +16 a +65 mil no km 1060 (≈ +5 a +18%): é o que o T-232 (pinturas) e o T-233 (peças)
  somaram. Porém o FPS agora está **mais alto** que o da T-235 (114–136 lá; 127–152 aqui), o que não vem de mais peças:
  é ruído da medida (não sei se outro programa, como um Godot aberto por outro agente, rodava junto; um Godot de 131 MB
  estava aberto no começo). Conclusão: **não dá para afirmar queda de FPS**; o custo visível é pequeno e o PC segue
  acima de 120 FPS nesse trecho. Comparação A/B exata (mesmo PC, dois commits lado a lado) continua **não medida**.

## 2026-10-26 · T-241 · Olhar para trás, esquerda e direita na corrida (pedido do Marco)

- **Segurar = olhar, soltar = volta.** Só a câmera do aparelho: nada em `scripts/sim/`, nada na rede (protocolo não muda;
  o olhar nem entra no `Commands`). Funciona por cima de **todas** as câmeras da T-198 (perto, padrão, longe, cinema,
  órbita): a câmera da corrida continua rodando por baixo e o olhar só troca a pose final (`RaceLook`,
  `road3d/race_look.gd`; ligação em `RaceCamView.apply_look`). Online e offline iguais.
- **As 3 vistas** (escolha do Claude, Marco confere nas capturas):
  - **Trás**: câmera 11 m na frente da cabine, a 6 m de altura (a mesma "câmera de perseguição" virada ao contrário),
    olhando 40 m atrás do baú. Mostra a frente decorada do caminhão e quem vem atrás por cima do baú.
  - **Esquerda / Direita**: "grua" 8 m acima, 3,5 m para o lado OPOSTO, sobre a frente do baú, olhando por cima do
    teto do próprio caminhão para o lado escolhido e um pouco para trás (≈110° da frente): o teto do caminhão fica
    embaixo na tela (o jogador sabe onde está) e aparecem a faixa vizinha e quem vem ultrapassando. Alta o bastante
    para nunca entrar num caminhão da faixa ao lado. (A 1ª versão, ao lado da cabine, mostrava só o ônibus vizinho de
    perto, sem o próprio caminhão: descartada.)
  - Todas passam pelo mesmo limite das câmeras da T-198 (entre as muretas, embaixo do arco do túnel e da praça do
    pedágio, fora do baú).
- **Transição**: 0,24 s para entrar e 0,28 s para voltar, com início e fim suaves; quando a câmera passa de trás para a
  frente do caminhão (olhar para trás) leva 0,34 s e faz um arco **por cima** da cabine (+3,2 m), nunca atravessa o
  caminhão. Trocar de lado direto (esquerda → direita) vai de uma vista para a outra sem voltar.
- **RaceFeel (T-219)**: a vista do olhar segue o caminhão com o mesmo atraso da câmera (`cam_follow_rate`), recebe o tremor
  das batidas já multiplicado por "Reduzir tremor da câmera" e para junto no congelamento das batidas. FOV fixo (58° trás,
  60° lados): o "zoom" de velocidade só faz sentido olhando para a frente.
- **Retrovisor some enquanto olha** (qualquer direção): a tela já é a vista de trás/lado, e no lugar dele aparece o aviso
  "OLHANDO PARA TRÁS / À ESQUERDA / À DIREITA" com o ícone de olho (Lucide `eye`). Isso também economiza a segunda
  renderização enquanto olha. Soltou, ele volta como estava.
- **Cortes** (abertura, contagem, cortes de largada/chegada, demo, resultado): o olhar é largado na hora.
- **PC (teclado)**: segure **Q** = esquerda, **E** = direita, **X** = trás (Q+E juntos também = trás). Q/E/X não eram
  usados na corrida (a câmera livre F1 usa Q/E só com a corrida congelada).
- **Controle**: **analógico direito** para a esquerda/direita = olhar para o lado, **para baixo** = trás; **RB** ou
  **apertar o analógico direito (R3)** = trás. Botões já usados (A Passing, X buzina, Y câmera, Back retrovisor, Start
  pausa, gatilhos, analógico esquerdo) não mudaram. Ações `look_back`, `look_left`, `look_right` no `project.godot`.
- **Celular: UM botão de olho com deslize** (escolhido em vez de 3 botões pequenos). Fica acima e à direita da seta
  direita (no lugar espelhado da BUZINA), raio 20 (× tamanho dos botões). **Segurar = trás**; com o mesmo dedo,
  **deslizar para a esquerda/direita** = olhar para aquele lado (aparecem as 3 opções ESQ · TRÁS · DIR em volta do botão,
  a escolhida acesa); voltar ao centro = trás; soltar = volta. Por quê: o polegar esquerdo só toca nas setas de vez em
  quando (o direito fica no acelerador), então é ele que olha, e um botão ocupa menos tela que três; três alvos
  pequenos juntos geram toque errado. O dedo que começou no olho nunca vira seta (deslizar por cima da seta não troca de
  faixa) e um dedo que entra deslizando no olho não começa a olhar. O velocímetro/radar/retrovisor continuam livres do
  botão (o `HudLayout` já desvia de todos os botões; testado em 16:9 e 20:9, tamanhos 0,7–1,5).
- **Capturas**: `--look=back|left|right` força o olhar (e mostra o botão apertado no celular); `tools/capture_t241.sh`.

## 2026-10-26 · T-239 · Luzes: freio vermelho, setas em cima da lâmpada, porta do baú sem luzes

- **Freio = todas as luzes vermelhas** (pedido do Marco). Entram: luzinhas de marcação (fileiras, sobrancelha, teto),
  fundo luminoso do andon, LEDs e neons das peças da oficina e Clássicas, lanternas `lamp_tail` dos para-choques novos
  (brilham 1,5×), lanternas vermelhas de fábrica (brilham 2×) e a mancha de neon no chão. **Ficam como estão** (decisão
  do Claude, Marco confere): os **faróis brancos** e a luz de ré branca (mesmo material do farol), o **texto** do andon e
  o acrílico com arte (são letreiro, não lâmpada) e a **seta**, que continua âmbar piscando por cima do vermelho (como
  num caminhão de verdade). O padrão de pisca (sequencial etc.) para enquanto freia (tudo fixo). **De dia** as luzinhas
  estão apagadas: freando elas **acendem** em vermelho (75% do brilho da noite), para o freio aparecer. Transição de
  0,08 s para acender e 0,15 s para apagar (sem piscar). Só muda uniformes do material de luz de cada caminhão (nada
  recompila).
- **Quando acende**: freio a partir de 15% do pedal, apaga abaixo de 5% (histerese: o freio proporcional dos bots não faz a
  luz piscar). Vale para jogador, rivais, bots e online. **Protocolo 19**: 1 byte por caminhão no snapshot (`flags2`, bit 0).
- **Seta em cima da lâmpada**: a seta agora é uma **cópia acesa da própria lâmpada** (mesmos triângulos, 4 mm na frente,
  âmbar) + um **halo** redondo de 0,5 m no centro dela (sem o halo, uma lâmpada de 6–15 cm some na tela a 10 m). Onde:
  - frente com para-choque da oficina: pontos `SIGNAL_L/R` da peça (como na T-233);
  - frente sem: a lanterna âmbar da quina da cabine, a que fica na altura do farol (até 12 cm acima);
  - trás com para-choque da oficina: a **lanterna mais de fora** de cada lado da peça (empate: a de cima). As peças só
    têm lanternas vermelhas (`lamp_tail`); a de fora pisca âmbar por cima — **não** viraram lente âmbar no Blender;
  - trás sem: a lanterna âmbar do para-choque de fábrica (homenagens, Canter, graneleiras);
  - os **baús base/leve/longo/carreta** só tinham a faixa vermelha fina embaixo: ganharam uma **lanterna de fábrica do jogo**
    (`StockRearLamps`): chapa preta em cada lado com 4 lanternas redondas (de fora para dentro: âmbar = seta, vermelha,
    vermelha, branca), logo acima da faixa vermelha, atrás do encaixe do para-choque da oficina (some quando ele é montado).
  - A seta **continua piscando durante a troca de faixa** (antes apagava no 2º toque); o HUD e o tique-taque também.
- **Porta traseira do baú sem luzes** (muda a decisão 1 da T-231): saem as colunas de lanternas (branca/vermelha/âmbar com a
  chapa e os aros), as luzinhas dos lados da porta e a fileira de cima da porta, em todos os baús fechados (17 + homenagens
  de baú + Canter + carreta), inclusive nos LODs. Feito no jogo (`RearDoorLamps`, triângulos dentro da zona `rear_doors`),
  **sem regerar os .glb**. Ficam: andon traseiro, fileira do teto, luzinhas das laterais, refletores pintados da borda de
  baixo, escada e trilhos. Baús abertos (graneleira, lona, tanque, caçamba) não têm porta: nada muda.

## 2026-10-26 · T-246 · Quadrado cinza no para-brisa (olhando para trás) era a fumaça do motor
- Causa: a fumaça do motor ferido (`Fx3D.set_smoke`, aparece com motor < 60%) saía de um ponto fixo (0; 2,4; -11) e
  cada baforada era um quadrado cinza sem textura. No baú curto (frente da cabine em -8,7) esse ponto fica solto no ar
  2,3 m na frente do vidro; de frente, as baforadas empilhadas viravam um retângulo cinza. Na garagem não aparece (sem fumaça).
- Correção na origem: `TruckNode.smoke_origin()` põe a fumaça na grade de cada caminhão (0,45 m abaixo do para-brisa,
  0,15 m para dentro do bico, pelas medidas do .glb) e a baforada virou redonda e macia (gradiente radial, entra e some).
  Em velocidade a fumaça fica quase escondida pela cabine (como já era no baú médio); parado, sai pela grade.
- Teste: `test_smoke_t246.gd` (fumaça abaixo do vidro e na frente da cabine nos 23+ caminhões; nada solto na frente do
  vidro; baforada redonda). Capturas antes/depois em `docs/capturas_t246/`. Protocolo não mudou (só visual).

## 2026-10-27 · T-240 · Cabine trocável e foguetes maiores (pedido do Marco)

- **Montagem em tempo de jogo, sem .glb por combinação** (decisão do Claude). Cada cabine e cada carroceria virou um
  .glb separado em `game/assets/vehicles/dekotora/truck/kit/` (`blender/scripts/build_t240_kits.py`): a cabine leva o eixo
  e as rodas da frente, a "sobrancelha" de luzes e os pontos de montagem da frente; a carroceria leva o chassi, o baú/carga,
  a decoração, as rodas de trás e os pontos dela. O jogo junta as duas (`TruckKit`) e as malhas de mesmo material viram
  uma só (em cache por combinação): **mesmas chamadas de desenho** de um .glb único. A cabine anda junto com o comprimento
  do baú (leve −2,8 m, longo +1,6 m).
- **Onde vale**: os 5 caminhões de homenagem aceitam as **6 cabines** (chata, JAC, curta, americana, plana larga, plana de
  4 faróis = 30 combinações). **As 2 cabines HAYATE também passam a valer nos baús leve, médio, longo e na graneleira**
  (8 combinações). As 16 combinações antigas (baú antigo × cabine antiga), o Canter e a carreta **continuam nos .glb de
  sempre** (nada mudou neles). Os 5 .glb únicos das homenagens (e LODs) saíram do jogo: o kit os substitui (o
  `build_t218_trucks.py` continua gerando-os só para as prévias, em `builds/`).
- **Vão entre cabine e carroceria**: as carrocerias de homenagem têm 8,2 m e foram feitas para cabine com costas em 8,45 m.
  Com as cabines JAC e curta (costas em ~9,5 m) fica um vão de ~1,3 m com o chassi e os escapamentos à mostra (o baú
  antigo crescia até a cabine; as carrocerias de homenagem — tanque, caçamba, lona — não esticam). Ficou assim de
  propósito (é como um caminhão de cabine curta com carroceria padrão); Marco confere nas folhas.
- **Comprar continua vindo de fábrica**: comprar um caminhão de homenagem pinta na cor de fábrica E monta a cabine de
  fábrica (`BodyDef.factory_cab`); depois o jogador troca na garagem (aba MODELO > CABINE). A cabine continua UMA por
  perfil (`profile.cab`): trocar de carroceria mantém a cabine escolhida (como a pintura).
- **Rivais e bots**: os de homenagem ficam com a cabine de fábrica (Trovão Rosa = rosa com a plana larga, etc.;
  `BodyDef.default_cab`), offline e online. **Protocolo 20** (o `cab` do descritor passa a valer nesses modelos e o
  cliente antigo não conhece as combinações novas).
- **Encaixes**: as 38 combinações novas foram medidas (`build_sockets.py` importa carroceria + cabine juntas):
  0 problemas de projeto; relatório de encaixe **5196/5196**; deque de 2 níveis: homenagem com chata/JAC/curta 96 de 96
  duplas, com americana 39, com as HAYATE 62 (como antes).
- **Foguetes maiores** (decisão do Claude sobre o "um pouco"): a seção cresce até **1,35×** (antes nunca passava de 1,0×)
  onde a faixa do teto deixa: 0,15 × 0,16 m → **0,20 × 0,21 m**. Nos baús com andon de fábrica nas pontas do teto (médio
  premium e baú rosa) o foguete era fino (0,13–0,16 m de faixa, escala 0,77–0,94) espremido ao lado dos andons; agora a
  medição escolhe a faixa larga (0,34 m) mesmo um pouco mais curta (≥ 85% do trecho mais longo), e o foguete **para
  antes dos andons** em vez de passar ao lado deles (base: 8,19 → 7,74 m). Não sobe acima do limite de 0,38 m do encaixe,
  não encosta no contorno de LED (mesma folga) e fica por cima da pintura do teto (como antes). Ganho: +35% nos baús de
  faixa larga, +43% no médio, +75% no rosa. Preço/peso não mudaram.
- **Custo no APK** (medido nos arquivos importados `.scn`): kits = 16,4 MB contra 9,1 MB dos 5 .glb únicos de antes:
  **+7,3 MB** (+2,6 MB pelas 25 combinações novas das homenagens; +4,7 MB pelos 4 baús antigos para as cabines HAYATE,
  sem LOD) + ~1,4 MB de JSON de encaixes. Montar uma combinação nova pela 1ª vez custa ~0,2–0,45 s no PC (juntar as
  malhas; depois fica em cache). Celular não medido.
- **Conhecidos, não mexidos** (já existiam nos .glb antigos): a cabine americana tem 3–4 luzinhas da sobrancelha soltas
  no ar na frente do capô; no baú leve e no longo o andon da frente do teto fica muito alto (só os pés aparecem, sobem
  para fora da tela). Os kits copiam o mesmo código, então aparecem igual.

## 2026-10-27 · Respostas do Marco à T-240

- Foguetes: "um pouco maior e mais largo um pouco" que o tamanho da T-240 (T-252).
- Corrigir as luzinhas soltas na frente da cabine americana e o andon da frente do teto alto demais nos baús leve e longo (T-252).
- Vão entre cabine e carroceria nas combinações novas: fechar (T-251).
- Pasta `t240_antes` pode ser apagada (já não existia em 2026-10-27).

## 2026-10-27 · T-251 · Cabine encostada na carroceria em todas as combinações (pedido do Marco)

- **A carga estica para a frente até a cabine** (decisão do Claude sobre o "fechar o vão"): o baú/tanque/caçamba/lona do
  kit cresce no comprimento, do ponto 0,5 m da traseira até a frente da carga, até ficar a uma folga fixa das costas da
  cabine: **0,25 m** quando a carroceria tem escapamentos de fábrica (eles ficam nesse vão, como na cabine chata) e
  **0,06 m** sem eles (baú de alumínio). Feito no jogo ao montar o kit (`TruckKit._fit_body`, em cache por combinação,
  também nos LODs) e igual na medição do Blender (`truck_measure.kit_stretch`), com as medidas em `truck/kit/*.json`
  (`front`/`gap`/`y0` da carroceria, `back` = costas da cabine). Quanto estica: JAC/curta ~0,9 a 1,5 m (+12% a +21% de
  comprimento da carga: caçamba mais, lona/rosa menos); chata/HAYATE/americana 0 a 0,43 m (tanque e caçamba tinham folga).
- **O que NÃO estica**: chassi, longarinas, tanques, rodas e eixos (malhas `frame_*` do .glb, juntadas de volta depois de
  esticar), o neon de baixo do chassi. Os escapamentos de fábrica e os comprados (`MOUNT_STACK_*`) andam junto com as
  costas da cabine (`TruckKit.front_shift`), ficam sempre no vão.
- **Simulação não muda**: o comprimento do caminhão na pista (`BodyDef.length_m`), colisão e peso são os mesmos; é só
  visual. Protocolo continua 20. Os 16 caminhões antigos (.glb próprio), o Canter e a carreta não mudaram (já encostavam);
  os baús antigos com cabine HAYATE também não esticam (já encostavam).
- **Efeito colateral aceito**: o mural da gueixa do baú rosa e as faixas/luzes da lateral esticam junto (até 13% com a
  JAC/curta). Peças da oficina (foguete, contorno, murais T-232, saias) já seguem o comprimento medido de cada combinação
  (encaixes refeitos: relatório 5196/5196).

## 2026-10-27 · T-252 · Foguete maior, andon do leve/longo e luzinhas da americana (respostas do Marco à T-240)

- **Foguete**: a seção agora cresce até **1,65×** (T-240: 1,35×) e fica **10% mais larga que alta** (`wide_k` 1,1 no
  catálogo, sem passar de 90% da faixa medida do teto): nos baús de faixa larga (0,34 m) o foguete redondo vai de
  0,20 × 0,21 m para **0,27 × 0,26 m** (largura × altura). Continua abaixo do limite de 0,38 m de altura do encaixe.
- **Andon da frente do teto no baú leve e no longo**: estava a ~7 m (só os pés apareciam). Causa: depois de esticar o
  baú, o script lia posições velhas da cena (faltava `view_layer.update()`) e somava a altura duas vezes. Corrigido em
  `build_truck_3d.py`; .glb do leve/longo (chata e americana) refeitos; o kit (HAYATE) já usa o mesmo código.
- **Luzinhas soltas na frente da cabine americana**: 3–4 luzes da "sobrancelha" caíam fora da casca (o raio não
  encontrava a lataria e a luz ficava no ar na frente do capô). Agora a luz sem lataria atrás é pulada
  (`kw_cab.surf` devolve normal vazia, `deco.cab_brow` pula). .glb da americana e o kit `cab_americana` refeitos.

## 2026-10-28 · T-234 · Oficina lote 5: as lacunas da seção 19 (rodas, escapamento, grade, buzina, interior, adesivos)

- **As 3 propostas de cada lacuna viraram peças** (a folha `docs/capturas_t211/proposta_lacunas.png` tinha 3 por
  categoria; o Marco pediu "modelar pelas propostas" sem escolher uma): 15 peças 3D/arte + 11 adesivos. Números em
  `BALANCEAMENTO.md` (seção T-234, proposta). Código: `blender/scripts/build_t234_parts.py`, `game/scripts/truck/lot5_fit.gd`.
- **Calotas**: uma em cada roda de fora (gira com o pneu), escalada pelo raio de cada roda (`wheel_r`, Canter 0,44 m).
- **Escapamentos**: no meio do vão cabine–carga; a seção encolhe onde o vão é estreito (baú de alumínio, 11 cm).
- **Grade (refeita com a referência do Marco, `docs/Murais/referencia grider.docx`; imagens em
  `docs/Referencias/grade_t234/`, fora do Git: telas "pintura geral" do original)**: painel de acrílico ACESO com arte
  (atlas da T-211: ondas, sakura, raios), barras/lâminas por cima, fileiras de LED com a cor de luz separada da cor da
  peça (T-214) e emblema de asas com miolo aceso no meio. Encosta no ponto mais à frente da cabine entre os faróis
  (medido por raios) e estica até a caixa de cada cabine; o emblema não deforma. Nas cabines planas (farol baixo) a
  caixa da grade sobe para cima da placa. Observação: a célula "raios" do atlas lembra a bandeira de raios; se o Marco
  preferir, trocamos por outra arte.
- **Buzina (pedido do Marco: mais para a frente, perto do quebra-sol)**: em cima da viseira, encostada na testa, cornetas
  deitadas apontando para a frente, na frente do deque (não cruza a caixa dele). O deque de 2 níveis (T-215/T-216)
  passou a respeitar o lugar da buzina (`StackArrange`/`StackFit`): a tabela continua 4.251 de 5.376 duplas.
  **Cabine americana: sem buzina** (teto curto: os canhões do deque de 2 níveis descem pela testa até a viseira e
  bateriam nela; com a buzina ali, a americana perderia todas as 39 duplas). A peça fica guardada e a garagem avisa.
  A 1ª versão (no topo da carga, atrás do andon de fábrica) foi descartada.
- **Interior**: o vidro do jogo é opaco; o interior é uma ARTE (render 3D nosso: cabine com painel, volante à direita,
  bancos + cortina franzida / lustre de cristal / estofado capitonê) colocada 4 mm na frente do para-brisa, seguindo a
  curvatura do vidro (grade 12 x 6 medida por raios), com bordas que somem e brilho de vidro. À noite só o que acende
  brilha (lustre, neon, mostradores). Não quebra (como as pinturas).
- **Adesivos**: as 9 frases da decisão 7 (Yuji Syuku), labaredas e sol nascente sobre ondas (não a bandeira de 16
  raios), brancos com contorno: o jogo tinge pela cor escolhida. Na pasta `game/assets/decals/`.
- **Bots**: calota nova em 1 de 3, grade nova em 1 de 4. **Protocolo 21**.

## 2026-10-28 · T-242 · Murais com imagens prontas (domínio público/CC0) e murais anime do Marco

- **9 pinturas da T-232 trocaram de arte** (mesmo id; quem comprou ganha a versão nova; rede igual): murais
  `mural_tora_take`, `mural_tora_yuki`, `mural_kabuki`, `mural_musha`, `mural_bijin_ogi`, `mural_bijin_tsuki` e traseiras
  `rearpaint_tora`, `rearpaint_kabuki`, `rearpaint_bijin`. 22 obras de 1668–1866 (Sharaku, Utamaro, Kuniyoshi, Kunisada,
  Kishi Ganku, Yamaguchi Sekkei, Soga Nichokuan) do The Met Open Access e do Cleveland Museum of Art Open Access, com a
  licença conferida na ficha de cada obra (lista em `docs/CREDITOS_MURAIS.md`). As imagens originais não vão para o Git
  (`python -I tools/fetch_t242_sources.py`); só o recorte final entra no jogo. Murais em 2048 x 512.
- **Brilho noturno só nos pontos escolhidos** (olhos dos tigres, lua, sol de Ise, vaga-lumes, feixe de luz, lâmina,
  molduras de neon, kanji das traseiras); o resto acende fraco (20%). Folhas antes/depois em `docs/capturas_t242/`
  (por peça: antes dia | depois dia, antes noite | depois noite, máscara) e no jogo `docs/capturas_t242/no_jogo.png`.
- **Exceção do Marco à regra "nada de imagem feita por IA"**: os 7 murais estilo anime em `docs/Murais/` foram gerados
  pelo PRÓPRIO Marco no Gemini e ele decidiu usá-los. Origem registrada como "gerada pelo Marco (Gemini)" em
  `docs/CREDITOS_MURAIS.md`, sem link de museu. Conferido: só personagens adultas, sem nudez explícita (estilo
  pin-up/capa de revista), nenhum texto ou kanji nas imagens (nada a espelhar). Arte de anime/mangá de terceiros continua
  proibida.
- **Murais anime = PROPOSTA, ainda fora do jogo** (o Marco aprova a folha `docs/capturas_t242/anime_proposta.png`
  antes): 5 murais com um desenho em cada lado (`blender/scripts/build_t242_anime.py`, tabela `lib/t242_anime.py`):
  neon (dir. "laterado D", esq. "lateral esquerdo"), quimono (dir. "lateral 4", esq. "lateral esquerdo 2"), lua
  (dir. "lateral", esq. faixa 3 de "lateral 3"), cyber (dir. "lateral 2", esq. faixa 2 de "lateral 3") e kitsune
  (dir. faixa 1, esq. faixa 4 de "lateral 3"). As imagens 1536 x 1024 com tarja preta viraram a faixa do meio (perto do
  rosto) e "lateral 3" (4 faixas de 6:1) foi cortada em 4 murais de 4:1 mantendo a personagem. Brilho: cidade neon,
  lua, lanternas, luzes do caminhão/carro, olhos do lobo e a borboleta azul (nunca no rosto/pele das personagens).

## 2026-10-28 · T-256 · Refino do lote 5: grade assentada, contorno de LED, arte na lata, disposição das cornetas

- **Grades mantidas** e acrescentado:
  - **Encaixe mais natural**: a grade inclina junto com a frente de cada cabine (`lean` medido por raios; JAC e curta
    têm a frente inclinada até 0,5 m na altura da grade) e um **colar** fino na cor do painel fecha a folga entre as
    costas da grade e a lataria em cada borda (no máximo 0,35 m). Grade de raios 13 x 9 gravada no encaixe (`grid`).
  - **Contorno de LED** em volta da grade inteira (moldura de 3 cm com uma fileira de LEDs; a cor dos LEDs é a mesma
    escolha separada da cor da peça, T-214).
  - **Arte na lata da cabine** (opção extra, de graça, por grade): sem arte / ondas / sakura / raios / nuvens (atlas da
    T-211). Com arte, a grade desce para os 58% de baixo da caixa e a arte é pintada NA CHAPA logo acima, seguindo a
    curva da frente, repetindo o desenho sem esticar; acende fraco à noite como os murais.
- **Cornetas da buzina**: opção do jogador (de graça) **dos dois lados** (padrão), **só à esquerda** ou **só à direita**
  — um conjunto em cada ponta da viseira (encaixes `horn_r`/`horn_l`). O deque de 2 níveis só desvia da buzina quando
  um canhão passa por cima dela: tabela igual (4.251 de 5.376). **Americana continua sem buzina** (motivo da T-234).
- Rede: o estilo leva `side` e `art`; ações `set_part_side`/`set_part_art`. **Protocolo 22.**

## 2026-10-28 · T-258 · Grupos de pinturas: Pinturas e Wallpapers

- Campo `group` nas entradas de pintura do catálogo (`PaintFit.group_of`); **sem o campo = "pinturas"** (catálogo e
  saves antigos continuam iguais; nenhuma peça mudou de id). Grupos: `pinturas`, `wallpapers`.
- Garagem: no seletor de Mural, Pintura da traseira e Pintura do teto, botões **Todos / Pinturas / Wallpapers** com a
  contagem (filtro lembrado entre os três). O interior (para-brisa) não entra nos grupos.
- Pipeline dos wallpapers do Marco: `blender/scripts/build_t258_wallpapers.py` (nomes `<nome>_mural_d/_mural_e/
  _traseira/_teto`, máscara opcional `_brilho`, brilho automático só em luz forte e colorida) e `tools/gen_t258_data.py`
  (catálogo com `group: "wallpapers"`, .tres, texto). Guia em `docs/CREDITOS_MURAIS.md`. Ainda não há wallpaper no jogo.
- Sugestão: os 5 murais anime pendentes (T-242) entram como **Wallpapers** quando aprovados.

## 2026-10-29 · T-266 · Imagens "Praia" do Marco no grupo Wallpapers

- 8 imagens de `docs/Murais/Paria/` (arte do Marco, criada por ele): **3 murais** com um desenho por lado
  (`wall_praia_raposa_dourada`, `wall_praia_raposa_tropical`, `wall_praia_amigas`), **2 traseiras** do arquivo
  "parte de traz - praia.png" (`wallrear_praia_verao` = painel 夏の海; `wallrear_praia_amigas` = raposa + coelhinhas;
  a folha tem dois painéis que servem sozinhos como porta, e o jogador escolhe) e **1 teto** (`wallroof_praia_raposa`, a 7ª
  imagem, sem par). Escolha do Claude: rosto à direita no lado direito, rosto à esquerda no lado esquerdo (as duas olham
  para a frente do caminhão). Preços: mural 30.000 ¥ / Destaque +22, traseira 14.000 ¥ / +12, teto 12.000 ¥ / +10.
- `PaintFit.uv_window` ganhou `focus` (rosto no centro do corte) e `keep` (fração mínima visível antes de esticar),
  opcionais por arte no catálogo; **sem os campos a janela é a central de antes** (pinturas antigas iguais).
- Peso: murais em **1536 x 512** (a mesma densidade dos murais da T-232), teto 320 x 960, traseira 768 x 640; VRAM +
  mipmaps. ETC2 (APK Android) 4,42 MB no total (eram 7,16 MB com 2048 x 684). PNG do Git com filtro por linha
  (`paint2d.save_png(filtered=True)`, mesmos pixels): 10,85 MB. Teste `test_apk_weight_budget` segura < 5 MB.
- Bots/rivais **não** usam os wallpapers (listas fixas em `TruckConfig`): protocolo não muda. Para ver no celular é
  preciso um APK novo.

## 2026-10-28 · T-260 · Som do motor das gravações reais (Iveco Daily, CC0)

- Os 4 mp3 do Marco (`docs/som caminhão/`, SFX Jar) são gravações de **Joseph Sardin / BigSoundBank, CC0** (licença lida
  nas páginas originais). Usamos os WAV originais (48 kHz, sem perda), baixados por `tools/fetch_t260_sources.sh` para
  `audio_src/engine/` (fora do Git). Os mp3 do Marco ficam onde estão (não usados, não apagados).
- O motor é um 4 cilindros (marcha lenta ~850 rpm, acelerações em vazio até ~3.300 rpm). Não há giro alto constante,
  então os loops saem por **reamostragem que segue o giro** (o ritmo das explosões fica exato no ponto) + grãos emendados
  (`tools/rec_engine_t260.py`). Mapa: lenta "truck engine" = `off_700`, lenta "truck engine #1" = `on_700`, aceleração
  leve = pontos 1000/1400, aceleração pesada = 1900/2500 (subindo = ON, caindo = OFF).
- Vozes: `i4` (leve/Canter) = o Iveco de verdade; `i6` (6 cil. pesado) e `i6t` (preparado) recriadas a partir dele
  (trechos a 1,5× o giro, ressonâncias ×0,80 / ×0,88, mais grave / mais brilho). **V8 continua sintetizado**.
- **Novo modo "rec" (Gravação real) é o padrão** no PC e no celular; Opções > Áudio > Som do motor tem também "Loops
  sintetizados" (os da T-197), "Sintetizador novo" e "Mistura" (mistura usa as gravações nos médios/agudos).
  `--engine-sound=rec|loops|synth|mix`. Só áudio: simulação e protocolo iguais.

## 2026-10-28 · T-259 · Grade refeita: adesivo na lataria da frente (pela referência do Marco), grade só grade

- O Marco não gostou das imagens DENTRO da grade (T-234/T-256). Relida a referência (`docs/Referencias/grade_t234/`,
  telas "pintura geral" do original): a arte é uma **faixa larga logo abaixo do para-brisa, de lado a lado**, e a grade
  embaixo tem só o emblema. Agora:
  - **Grade = só grade**: barras cromadas / colmeia dourada (textura de favos) / lâminas douradas + moldura com o
    contorno de LED (T-256) e o emblema de asas. Nenhum painel de arte dentro. Nomes: "Barras cromadas com LED",
    "Colmeia dourada com moldura de LED", "Lâminas douradas com neon".
  - **Adesivo na lataria da frente** (opção de graca da grade, a mesma escolha `art` da T-256: ondas, sakura, raios,
    nuvens): faixa de lado a lado da cabine logo abaixo do para-brisa (38% da altura entre a grade e o vidro, 14–40 cm),
    colada na curva da chapa (grade de raios `band` no encaixe), **recortada em volta de farol, lanterna, seta e placa**,
    com uma fileira de LEDs em cima e embaixo (a cor de LED da grade, mesmo pisca/freio) e brilho fraco à noite. A grade
    desce para baixo da faixa (`Lot5Band`).
  - Mantidos: contorno de LED da grade, encaixe inclinado + colar, cornetas esquerda/direita/dois lados.
- **Saves**: a escolha `art` (12–15) continua com o mesmo nome e valores: quem escolheu na T-256 passa a ver a faixa
  nova; nada a migrar (protocolo 22 igual).
- Observação: na referência a faixa parece ficar na parte de baixo do VIDRO; o Marco pediu na LATARIA, então ela fica
  na chapa logo abaixo do para-brisa. Na cabine chata a faixa é baixa (21 cm) porque o vidro desce muito.

## 2026-10-28 · T-263 · Retrovisor colado na lataria e escada ao lado da porta (capturas 111–113)

- **Retrovisor (o problema era o encaixe, não a peça)**: a haste era montada num ponto fixo (lateral da cabine na
  altura do vidro) e escalada pela largura da cabine; nas cabines curvas ela ficava a alguns centímetros da coluna. Agora
  a coluna do para-brisa é medida por raios em cada cabine (`truck_measure.pillar`, de fora para dentro, a cada altura,
  sem o vidro lateral e sem o espelho de fábrica) e a haste ganha **chapas de fixação com espaçador** que encostam na
  lataria (entram 3 mm), na altura certa (`StayFit`); o teste confere o contato por raios (`FrameContact`) e acusa vão
  de 4 cm. O espelho de fábrica some por pedaço (as caixas por ilha da malha e por material: o braço inteiro some).
- **Escada (correção do Marco: ao lado da porta, não atrás nem no baú)**: em pé na lateral da cabine, logo atrás da
  porta e do vidro dela, virada para fora e inclinada com a lateral (`truck_measure.ladder_side`, `SideLadder`), com
  espaçadores até a lataria; embaixo um **estribo** junto da soleira (acima do paralama quando a roda da frente fica
  embaixo) e **passa do teto da cabine com uma caixa de LED** no alto (cor de LED separada da cor da peça), como nas
  capturas 111–113. Onde o deque do teto passa por cima (cabines HAYATE planas, deque de largura total) a escada para
  embaixo dele. Agora serve em todos os caminhões (não é mais "só baú fechado"), **menos americana e Canter**: nelas a
  porta vai até o fim da cabine e não há chapa livre atrás dela (a loja mostra "não cabe"; ver PRECISA DECISÃO no LOG).
  Os trilhos passam 0,10 m do teto e a caixa de LED (0,16 m) fica por cima. Texto: "Escada da cabine (ao lado da
  porta)". Folhas (só prints nossos) em `docs/capturas_t263/`; a comparação lado a lado com as capturas 105–113 fica só
  local em `docs/Referencias/oficina/t263/` (arte de terceiros).
- **Histórico da escada nesta tarefa**: 1ª leitura (frente do baú, atrás da cabine, pelo catálogo da T-210) foi
  descartada pela correção do Marco; a T-233 a punha na lateral do baú. A leitura final segue a imagem: nas capturas a
  escada aparece POR CIMA da lateral da cabine, junto da porta.
- **Zonas protegidas**: a zona do para-brisa ganhou isenção `mirror_stay` (a caixa do vidro passa da coluna nas quinas
  arredondadas); em troca o teste novo reprova qualquer pedaço da haste na frente do vidro. Porta, roda, vidro da porta
  e janela de trás continuam protegidos (a escada começa depois do vidro da porta + 3 cm e acima da roda + 12 cm).
- Rede e save não mudam (só o encaixe visual e os modelos): **protocolo continua o mesmo**.

## 2026-10-28 — T-263: respostas do Marco
- Escada na americana e no Canter: opção (b), na quina da frente da carga, só nesses dois (T-267).
- Retrovisor fica como está (nasce na coluna, ~30 cm mais atrás); não esticar os braços por enquanto.

## 2026-10-29 · T-264 · Para-choques GRANDES da frente (capturas 054–062)

- **Leitura das capturas**: as 20 capturas 043–062 conferidas uma a uma. Os pares 054/055, 056/057, 059/060 e 061/062
  são a **mesma forma em 2 cores** (prata + marinho × preto + ciano, o "Alterar cor - L/R"), não desenhos diferentes;
  as "4 peças que faltavam" (055, 057, 060, 062) são as versões ALTAS dessas formas. A T-233 tinha feito versões baixas,
  só na frente do nariz. Tabela captura → peça em `docs/REFERENCIA_PECAS.md` seção 3.
- **5 peças novas** (`accessories/front_t264.py`): `fb_wrap_lamps` (054–055), `fb_wrap_tower` (056–057),
  `fb_wrap_chrome` (058), `fb_wrap_deck4` (059–060), `fb_wrap_deck_wide` (061–062). As 11 da T-233 continuam (versões
  baixas). Cor de fábrica = a da captura que o Marco citou (055/060 preto+ciano; 057/062 prata+marinho); a outra cor da
  captura sai pelo L/R. Neon e LED são materiais próprios (`deco_neon`/`deco_led`): a cor da luz muda separada da peça.
- **Encaixe**: a peça encosta no nariz (como a T-233), cresce até 0,62–0,82 m onde o farol deixa e **dobra a quina,
  correndo pela lateral até a roda da frente** ("abas"), medidas por raios em cada cabine (`truck_measure._wrap`): a aba
  para 2 cm antes da zona da roda, ou antes da porta quando o para-choque passa da altura dela (chata e JAC: ~0,39 m),
  ou antes de paralama/degrau saliente. O lado de dentro da aba fica 4 mm fora da lataria; uma tampa fecha o vão da
  quina arredondada. No jogo, `BumperWrap` estica só a faixa entre a placa e a aba (placa/grade não deformam) e só
  desloca a ponta da aba (faixa da ponta não deforma). LOD: malha simples de 35 m em diante.
- **Adaptações ao jogo**: a frente sai no máximo 0,62 m (a torre e os deques ficaram ~6 cm menos salientes que no
  primeiro rascunho para caber em todas as cabines); cabines de farol baixo (HAYATE, Canter) ficam com a peça baixa
  (0,34–0,37 m livres) e quem "cresce" é a aba e o deque; sem lâmpada na lateral da aba do cromado.
- **Bots e chefe**: bots também sorteiam `fb_wrap_lamps` e `fb_wrap_deck4`; o chefe (Imperador da Estrada) troca o
  `fb_deck_neon` pelo `fb_wrap_deck_wide`. Descritor/massa dos bots mudaram: **protocolo 23**.
- Números (peso, preço, fama) em `docs/REFERENCIA_PECAS.md` seção 3 são **proposta**.

## 2026-10-29 · T-267 · Escada na quina da frente da carga (americana e Canter)

- **Decisão do Marco (T-263, opção b)**: na cabine **americana** e no **Canter** a porta vai até o fim da cabine e não
  sobra chapa atrás dela; só nesses dois a escada vai na **lateral da carga, logo atrás da quina da frente** (baú ou
  carroceria). As outras cabines continuam com a escada ao lado da porta (T-263). Retrovisor não mudou.
- **Medida por raios** (`truck_measure.ladder_cargo`, chamada pelo `build_sockets.py` só para essas cabines): grade de
  raios de fora para dentro na lateral da carga, a partir da quina (atrás dos escapamentos e do contorno de LED da
  frente), até 0,70 m para trás. A escada fica no 1º lugar onde a lateral é lataria do fundo até pelo menos 0,80 m,
  quase plana na coluna do meio (espaçadores cobrem até 0,25 m), nada sai mais que ela acima da borda e **nenhuma luz
  de marcação/lanterna/vidro** fica atrás dela (colunas a cada 2 cm + 1,5 cm de folga dos lados). Largura 0,34 m,
  encolhendo até **0,20 m** onde as luzes de marcação apertam (baús base/leve/longo/rosa e graneleira: 0,20–0,22 m;
  alumínio, lona, caçamba: 0,34 m). Sobe do fundo da carga até **10 cm acima da borda de cima**, com a caixa de LED em
  cima (como a da cabine).
- **Contorno de LED do baú**: a escada fica **por fora** dele (4 mm de folga) e os espaçadores só entram nas faixas de
  altura entre as faixas do contorno (`sp_free`); o encaixe tem duas caixas (escada + espaçadores) para nunca cruzar o
  contorno. Vão medido a cada 1 cm atrás da escada; onde o vão muda de repente (friso, nervura) o jogo não põe
  espaçador ali e tenta 3 cm acima.
- **Tanque com americana**: sem escada (a lateral do tanque é curva; a loja mostra "não cabe"). Os outros 8 caminhões
  americana (base, leve, longo, graneleira, alumínio, lona, rosa, caçamba) e o Canter têm escada nos dois lados.
- Deque, viseira, escapamentos, foguete, contorno, saias e zonas protegidas: conferidos (`build_sockets` sem problema,
  `design_problems` vazio). Só os encaixes `ladder_r/l` desses 10 caminhões mudaram nos JSON.
- Rede e save não mudam (o descritor já levava a escada; só o lugar dela): **protocolo continua 23**. Quem já
  tinha escada com essas cabines (jogador, bots) passa a vê-la na carga.

## 2026-10-29 · T-265 · Saias laterais grandes (quase no chão, arco nas rodas, atrás da roda de trás)

- **Pedido do Marco**: saias MAIORES, quase no chão, contornando as rodas e também atrás da roda traseira, como nas
  capturas 085–094. As 8 saias da T-233 eram baixas (0,36 m) e só entre as rodas.
- **Mesmos ids, peça nova**: as 8 saias (`skirt_chrome_rails`, `skirt_neon_twin`, `_diamond`, `_dash`, `_arch`,
  `_green`, `_gems`, `_arrows`) foram TROCADAS pela versão grande, sem criar peças novas (as capturas mostram a saia
  grande; a versão baixa era a leitura errada). Quem já comprou fica com a peça; bots, rivais, pesos, preços e fama não
  mudaram: **protocolo continua 23** (só visual). Os `.glb` antigos (`accessories/skirt_t233/`) ficam no disco, sem uso.
  Se o Marco quiser as baixas de volta como opção, é só reativar `skirt_t233.py` com outros ids.
- **Forma (medida por raios em cada caminhão, `truck_measure.skirt_band`)**: da frente do baú (atrás dos escapamentos)
  até 2 cm antes da traseira; de 2 cm abaixo do baú até **0,22 m do chão** (o baú afunda até ~0,12 m nas lombadas,
  T-219); em cada roda um **recorte em arco** = círculo do pneu + **7 cm** (o baú balança e afunda com a mola), que cresce
  de 1 em 1 cm (até +8 cm) até contornar o para-lama de fábrica; abaixo do centro da roda o recorte desce reto até o chão
  (forma de caixa de roda). Tanque, bateria, degraus e os postes da lona **cortam** a saia (trecho para antes e volta
  depois): zonas protegidas por raios na altura que a saia ocupa naquela coluna. Entre as rodas do eixo duplo sobra um
  "pilar" de saia; atrás da última roda a saia vai até a traseira.
- **Zona protegida da roda = cilindro** (`round`: pneu + 3 cm) em vez da caixa: a saia usa os cantos da caixa da roda
  sem tocar o pneu. Vale para todas as peças (só afrouxa; nada que passava deixou de passar). As caixas do encaixe da
  saia são "degraus" de 3 cm em volta do arco (`socket_rules.skirt_boxes`).
- **Montada no jogo** (`SkirtFit` + `SkirtShape` + `SkirtMesh`): o painel com o recorte, os frisos cromados (topo,
  pontas e em volta do recorte) e as fileiras (faixa, traços, enfeite repetido, trilho) são feitos no jogo a partir do
  desenho no catálogo (`skirt`); os enfeites (losango, pedra, seta comprida, marcador, trilho e poste) vêm modelados do
  Blender (`accessories/skirt_t265.py`, `MOTIF_*`). Assim a mesma peça serve em todos os 55 caminhões sem um `.glb` por
  caminhão. Malha de longe (LOD) de 35 m em diante (≤ 10% dos triângulos). Pior caso 1.376 triângulos por lado.
- **Luzes**: neon (`deco_neon`) e LED (`deco_led`) com cor separada da estrutura (garagem: cores L/R + cor do neon/LED);
  acendem à noite; quebrada fica no lugar (inclina 2° de lado), luzes apagam e o cromo vira aço.
- Garagem: o texto do encaixe da escada virou "Escada (ao lado da porta ou na quina da carga)" (T-267).
- Catálogo: `dimensions_m` da saia = a maior saia montada (um lado) num caminhão jogável (0,10 × 1,08 × 10,93 m, baú
  longo com cabine curta), lida dos encaixes; o teste aceita até 11,5 m de comprimento só para a saia (as outras peças
  continuam até 6 m).

## 2026-10-29 · T-271 · Garagem em 3 áreas, com miniaturas renderizadas e ficha única

- **Pedido do Marco**: refazer a garagem com cara de jogo comercial sem reconstruir do zero: categorias à esquerda
  (~27%), caminhão 3D de verdade no centro, loja/ficha à direita, cartões com miniatura em 2 colunas, ficha única com
  dados reais, barra de baixo agrupada, paleta própria. Reaproveitado: palco 3D (`GarageStage`), prévia T-171
  (`GaragePreview`), compra/instalação/venda/reparo do `GameState`, cores L/R e letreiro (`GarageDecoStyle`), deque de 2
  níveis, adesivos, buzinas, ficha técnica (`GarageInfoPanel`), rolagem por toque (`TouchScroll`).
- **Não mudou**: preços, fórmulas, progressão, protocolo de rede (continua 23), formato do save. A tela só lê e chama
  as mesmas funções do `GameState`.
- **Layout** (`GarageLayout`, só containers e proporções 27 : 49 : 24): ESQUERDA = 4 abas + subcategorias fixas + lista
  com rolagem; CENTRO livre (o caminhão é enquadrado no meio dessa área: `GarageStage.frame_area`, que também afasta
  um pouco nas vistas de lado `VIEW_FIT` para o caminhão inteiro caber entre os painéis; o zoom do jogador não é mais
  zerado a cada clique); DIREITA = ficha. Base 960×540 `canvas_items/expand`: 1920×1080, 1600×900 e 1366×768 dão o
  mesmo layout (só a escala muda); no celular 20:9 as 3 áreas crescem na mesma proporção.
- **Categorias só com o que existe nos dados** (`GarageCategories`): MODELO > Carroceria, Cabine ("Chassi" não é escolha
  separada no jogo: vem com o modelo); DECORAÇÃO > Frente, Teto, Lateral, Traseira, Rodas (calotas), Interior (interior
  da cabine), Pintura, Luzes, Adesivos; MECÂNICA > Motor, Turbo, Escape, Extras (freio-motor, pneus esportivos), Buzina
  (não há câmbio nem suspensão no jogo); REPARO > Tudo. Nada foi inventado.
- **Encaixes**: em cada lugar do caminhão um seletor compacto FIXO acima da lista (anterior / nome + lista que abre na
  própria tela / próximo) e os cartões do encaixe aberto na lista que rola (a lista rola até a peça escolhida) (antes: 28 botões e a lista de peças no painel da direita).
- **Cartões** (`GarageCards`, 2 colunas): miniatura, nome, etiqueta de raridade (texto na cor da raridade; "Clássica"
  para as antigas), linha de estado com ícone + texto (preço, POSSUI, INSTALADA, cadeado + Fama, NÃO CABE, preço em
  vermelho sem saldo) — nunca só cor; selecionado = borda ciano.
- **Ficha única** (`GarageSheet`/`GarageSheetMore`): miniatura grande, nome, encaixe · lugar, raridade, estado; AÇÕES
  logo em cima (COMPRAR E INSTALAR, SÓ COMPRAR, INSTALAR, REMOVER, VENDER, VER NO CAMINHÃO / VOLTAR AO ATUAL, motivo
  quando não dá: falta Fama/saldo); DADOS (peso, durabilidade, destaque, proteção, Fama); COMPARADO AO ATUAL (massa,
  0–100 e destaque da montagem com a peça, pelo `GameState.preview`, contra a instalada no encaixe); cores/luzes/
  letreiro da peça comprada e o 2º nível do deque. A antiga faixa "PRÉVIA" do painel direito saiu (as ações dela estão
  na ficha); a etiqueta "◉ PRÉVIA · peça" no alto do centro ficou. O botão "VER DE NOITE" por encaixe saiu (repetia o
  DIA/NOITE da barra de baixo).
- **Miniaturas renderizadas dos modelos reais** (`tools_dev/make_thumbs_t271.gd`, janela): cada peça é montada de
  verdade num caminhão (mesma montagem da garagem/corrida, com a variante de cor da peça), o caminhão vai para uma
  camada que a câmera não vê e a câmera enquadra só a peça (lado direito; calotas de fora); ângulo por lugar (frente,
  teto, lateral, traseira, rodas, interior; foguete/contorno do teto de lado e de cima), mesma luz, PNG 320×200 com
  transparência. Escada, retrovisor e escapamento alto levam a silhueta escura do caminhão atrás (sozinhos viravam um
  risco). Modelos = caminhão inteiro na cor de fábrica; cabines = frente do baú médio. 183 peças + 10 modelos + 6
  cabines; importadas como WebP com perda (≈ 5–10 KB cada no APK, ~1,5 MB no total; PNG no Git ~7 MB).
  Sem arquivo (ex.: motor, turbo, escape, que não têm modelo 3D) cai num ícone do lugar/tipo (`PartThumbs`):
  dá para pôr miniaturas novas depois em `assets/ui/thumbs/<tipo>/<id>.png` sem mexer no código.
- **Paleta da garagem** (`GarageStyle`, só a garagem; as outras telas continuam com o `UiTheme`): rosa #FF1685,
  ciano #00DDF5, fundo #101018, painéis #191923, secundário #242431, texto #F1F1F5, texto secundário #9299B0,
  lendário #FFC83D (cores do pedido do Marco; fora da paleta de pixel art, que é dos sprites).
- **Ícones novos** (desenho nosso no traço dos Lucide): frente, teto, lateral, traseira, roda, banco, sol, lua,
  lâmpada, adesivo, buzina e setas.
- **Animações curtas** (tween de modulate, barato): troca de categoria (a lista e a ficha aparecem suaves), brilho no
  cartão escolhido, brilho na ficha e no cartão ao comprar, aviso que aparece pulsando, câmera que já deslizava entre
  as vistas, vista atual destacada na barra de baixo.
- **Conjuntos salvos (Estrada/Exposição/Noturno): NÃO feitos.** O perfil guarda uma montagem só (`installed`,
  `paint`, `light_pattern`, `decals`); não existe mecanismo de preset. Fazer exigiria um campo novo no save (lista de
  montagens com nome) — mudança no formato do save, fica para o Marco decidir.
- **Prévia de modelo (carroceria) antes de comprar: NÃO feita.** O palco monta o modelo a partir do perfil; mostrar um
  modelo não comprado precisaria mexer no `GarageStage`/perfil. Hoje a ficha mostra a miniatura, capacidade, carga,
  preço e Fama.
- **Testes**: o executor de testes desliga o "Modo de teste" do Marco (T-268) só na memória antes de cada arquivo
  (com ele ligado o dinheiro é infinito e os testes de compra falhavam no PC dele). `--demo` da garagem também.

## 2026-10-30 · T-272 · Decisão do Marco sobre a auditoria (P1–P20) e etapa 2: caminhão de fábrica limpo

- **Decisão do Marco (2026-10-30): "pode aplicar o recomendado"** = todas as opções ★ das perguntas P1 a P19 da seção 7
  de `docs/AUDITORIA_T272.md`: P1 (a) peça removida devolve o preço cheio e sai do perfil; P2 (a) "Caixa lateral" sai
  inteira (3 peças + encaixe); P3 (a) as 2 lanternas traseiras saem; P4 (a) "Mural: sol e ondas" sai junto com "Mural:
  raios"; P5 (a) homenagens limpas e a gueixa vira mural de fábrica grátis e removível do baú rosa; P6 luz funcional =
  faróis, setas da frente e lanternas de trás do para-choque (o resto sai, inclusive o andon 銀河丸); P7 (a) bots e rivais
  ganham mais peças da loja (exige protocolo novo: fica para a etapa 3); P8 (a) nenhum caminhão Dekotora com placa
  (trânsito mantém); P9 (a) grade × frisos: instalar um tira o outro; P10 (a) deque estica até a carga nas HAYATE; P11
  trilho da escada 0,30 m acima do teto e caixa de LED 0,24 m; P12 (a) contorno de LED da porta de trás como peça nova;
  P13 (a) LED no retrovisor como opção da peça + degraus/para-lamas com LED como peças novas; P14 (a) faróis auxiliares
  só nos para-choques com lugar; P15 (a) grades por família de cabine + grades novas; P16 cobertura de lona da graneleira
  e da Lona verde intocada, tampas com imagem/cor/LED; caçamba "tapada" = lona preta enrolada (só visual); P17
  frente/teto/retrovisor/degraus/escada = cabine, o resto = carga, rodas da frente com a cabine, mecânica do perfil, e
  pintura (a) uma cor para a cabine e outra para a carga; P18 modelos salvos separados de cabine e de carga (até 10),
  instala só o que tem e cabe; P19 peça que não cabe continua sua e sai da montagem, sem reembolso. **P20** (palavra
  "Controno" solta no fim do docx) ficou sem resposta: tratada como sem observação extra.
- **Etapa 2 feita no jogo, sem regerar os .glb** (como a `RearDoorLamps` da T-239): `StockClean`
  (`game/scripts/truck/stock_clean.gd`) corta por peça solta (`LampMesh`) e pela forma/lugar, em todas as 55 combinações
  jogáveis e nos LODs: luzinhas de 7,5 cm (12 triângulos, nunca `lamp_white`: fileiras do baú, sobrancelha abaixo do
  para-brisa, grade lateral das abertas, armação da graneleira), marcadores laterais âmbar (4 × 7 × 16 cm), andons
  (painel `andon_panel`, kanji, luzinhas rosa, moldura e pés cromados) e o neon ciano de baixo (`lamp_cyan` comprido e
  baixo). As zonas `front_lamp_*` dos encaixes não servem de guarda (englobam as pontas da sobrancelha). Nos LODs as
  luzinhas são simplificadas: sai a peça a menos de 7 cm de uma tirada do modelo cheio (mesmo material).
- **Fica** (P6): faróis, lanterna âmbar da quina (seta), lanternas/refletores de trás, rodas, retrovisores, estrutura
  (trilhos, torii da graneleira sem o andon, molduras) e as luzes que vieram com os modelos de cabine/chassi de terceiros
  (ex.: as 5 luzes de teto da cabine chata, os marcadores da cabine americana). A lona preta da graneleira e a da Lona
  verde não mudam.
- **Mural de fábrica = cor da pintura**: a malha `mural` fica (adesivos e `DecalPlacer.bau_box` usam), sem textura, cor =
  `set_paint_color` exata, com as normais da chapa e sem a luz falsa das luzinhas (`MuralGlow` só na decoração antiga e
  nas pinturas compradas). Vale para baús, tampas da graneleira e Canter.
- **Sem placas** (P8): `TruckNode.show_plates` (falso) — nenhum caminhão Dekotora (jogador, bots, rivais, online) cria
  placa; o trânsito mantém as dele. O fundo branco da placa que faz parte de algumas peças e do baú continua (a etapa 7
  traz a categoria Placas).
- **Gueixa = peça de fábrica do baú rosa** (P5): `mural_geisha_pinkbox` (slot `mural`, ajuste `paint` com a arte e os
  neons de sempre, `aspect` 3,55 = o retângulo do baú rosa, então a arte estica como antes), preço 0, peso 0, Fama 0
  (destaque não muda). Campos novos: `PartDef.factory_of` (só cabe/aparece nesse modelo; só quem tem o modelo pode
  pegar de novo, de graça) e `BodyDef.factory_parts` (comprar o modelo dá e instala). Quem já tinha o baú rosa ganha a
  peça uma vez na migração (`factory_granted`; instala só se o baú rosa está em uso e o mural vazio; vender não faz
  voltar). Bots com baú rosa sem mural sorteado (offline e sala online) e o rival Trovão Rosa usam a gueixa
  (`TruckConfig.with_factory_parts`). Sem mudar `SAVE_VERSION` nem o protocolo (peça de peso 0: física igual; cliente
  antigo ignora o id desconhecido).
- **Decoração antiga só para comparar**: `TruckNode.factory_deco = true` (`shot_t231.gd --factory-deco`).
- **Não mudou**: física, preços, economia, rede/protocolo (continua 23), encaixes (`truck/sockets`), `.glb`. A escada da
  quina (T-267, estreita por causa das fileiras de luzinhas) continua estreita até regerar os encaixes (etapa 5).

## 2026-10-30 · T-273 · Montagem por cabine e por carga, pintura em duas cores e modelos salvos

- **Pedido do Marco**: modificar uma cabine ou uma carga não leva a modificação para outra (cada uma fica no padrão
  dela) e salvar modelos (presets) para reutilizar. Aplicadas as opções ★ da auditoria (P17, P18, P19).
- **Divisão (P17)**: CABINE = para-choque e friso da frente, grade, enfeite e faróis auxiliares da frente, retrovisor,
  interior, viseira, deque (+ 2º nível `andon_top`), buzina, degraus, escada (também na americana/Canter, onde ela fica
  na carga) e escapamentos altos (ficam no vão atrás da cabine). CARGA = todo o resto (lateral, traseira, pinturas do
  baú, saias, para-lamas, contornos/LEDs, foguete, mural, calotas). Encaixe novo cai na carga
  (`ProfileBuilds.CAB_SLOTS`). Adesivo "cabine" vai com a cabine; laterais e traseira com a carga. **Do perfil inteiro**
  (não mudam na troca): mecânica (motor, turbo, escape, freio-motor, pneus, buzina tocada), cores/luzes das peças
  (`part_style`, a cor paga vale na peça em qualquer caminhão) e o padrão das luzes.
- **Calotas: decisão provisória**: P17 pede "rodas da frente com a cabine e de trás com a carga", mas hoje a calota é
  UMA peça para todas as rodas; separar frente/trás = duas peças no caminhão (peso e destaque mudariam: o Marco pediu para
  não mexer em física/economia). Ficou: calotas = carga. **Precisa do Marco** se quiser frente e trás diferentes.
- **Pintura (P17 a)**: `paint` continua sendo a cor da CARGA (e do mural de fábrica); campo novo `cab_paint` = cor da
  CABINE. Garagem: DECORAÇÃO > PINTURA tem CARGA / CABINE no alto. O destaque da pintura conta a cor da carga (como
  antes, sem mudar a economia). Visual: `PaintSplit` marca cada malha `paint_white*` como cabine ou carga pelo centro de
  cada triângulo (corte = 3 cm à frente da carga medida nos encaixes; o meio do vão cortava a parede de trás da cabine
  curta) e divide as malhas que juntam as duas partes (baús leve/longo, graneleira, Canter, JAC/curta em alguns
  modelos); só quando as cores diferem (bots e rivais de cor única não pagam nada). Rede: descritor com `cab_paint`
  (sem o campo = cor da carga).
- **Troca de cabine/carga** (`GameState.select_cab/select_body`, `BuildOps.switch_to`): guarda a montagem da parte que
  sai em `builds` e põe a guardada da que entra; nunca usada = padrão de fábrica (cabine sem peças, carga com as peças de
  fábrica que o jogador tem, como a gueixa do baú rosa; cor = a de fábrica do modelo em uso, branco nos baús antigos).
  Só entram peças que o jogador ainda tem. O Canter tem cabine fixa: as peças de cabine dele ficam na montagem "canter".
  **Comprar um modelo** começa a carga nova de fábrica e troca para a cabine de fábrica (a montagem guardada dela, se
  houver). Antes a compra pintava o caminhão inteiro; agora a cabine que não muda mantém a cor.
- **Peça que não cabe (P19)**: continua do jogador e fica guardada na montagem, sem aparecer nem contar (regra de antes,
  T-231); ao carregar um modelo salvo ela não entra e aparece na lista "O que falta". Reembolso: nada muda nesta tarefa.
- **Modelos salvos (P18)**: MODELO > SALVOS, separados CABINE / CARGA, até 10 de cada, nome de até 24 letras (mesmo
  nome, sem diferença de maiúsculas, substitui). Guardam peças, cor e adesivos da parte e de onde saíram (`from`).
  CARREGAR instala só o que o jogador tem e cabe no caminhão atual (cor da loja só com a Fama; adesivo que sumiu sai) e
  lista o que falta com o motivo (você não tem / não cabe aqui / saiu do jogo / pede mais Fama). APAGAR pede um segundo
  toque. Podem ser carregados em qualquer cabine/carga (não só na de origem). Não guardam a cor paga das peças (é da peça).
- **Save**: `SAVE_VERSION` continua 1 (a regra que cria perfil novo com outra versão não mudou). Campos novos opcionais
  `cab_paint`, `builds`, `presets` criados por `ProfileBuilds.migrate` (dentro do `migrate_profile`, idempotente, sem
  mudar `rev`): a montagem atual (`installed`, `decals`) continua sendo a da cabine e da carga em uso; as outras começam
  no padrão; a cabine fica com a cor de antes. Conferido no perfil real do Marco (cópia) e numa fixture com a mesma
  estrutura (`tests/fixtures/profile_v1_t273.json`). Perfil de modelo pago não comprado (modo de teste desligado) volta
  ao baú médio guardando a montagem do modelo pago (antes as peças iam para o baú médio).
- **Rede: protocolo 24.** Ações novas validadas no servidor pelas mesmas regras: `select_body`, `select_cab`,
  `set_paint` ("cab|body:#hex"), `set_decals` (JSON, um por lugar, sem caminho), `set_light_pattern`, `save_preset`,
  `load_preset`, `delete_preset` ("cab|body:nome"). Antes a garagem escrevia carga, cabine, pintura, adesivos e luzes
  direto no perfil local, e o servidor não sabia (o próximo `s_profile` desfazia); agora o servidor guarda tudo, inclusive
  os modelos salvos. `_sanitize_loadout` aceita `cab_paint` como aceita `paint`.
- **Não mudou**: física, preços, economia, destaque, bots, rivais, perfil de demonstração, modo de teste (T-268).
- **Depuração**: `--demo --t273=<passo>` (cab_chata, cab_jac, cab_back, body_leve, body_back, paint2, preset_list,
  preset_load) e `bash tools/capture_t273.sh`; sondas `tools_dev/probe_t273.gd` (corte da pintura em todas as
  combinações) e `tools_dev/check_migrate_t273.gd -- --profile=ABS.json` (migra uma CÓPIA e compara).

## 2026-10-30 — Calota única (T-273, P17)
- Decisão do Marco: uma única calota para a frente e a traseira (calota = peça da carga, como já está). Não separar calotas dianteiras e traseiras.

## 2026-10-30 · T-272 etapa 3 · Peças retiradas, compatibilidade real, grade × frisos e bots/rivais com mais peças

- **Peças retiradas** (pedido do Marco + P1–P4 ★): `fb_chrome_steps` (para-choque cromado em degraus), `fb_gold_wing`
  (asa dourada), `front_crest_ornament` (ornamento frontal), `side_trim_set` (frisos laterais), `side_box_decor`,
  `kw_fuel_tank`, `jac_toolbox` (caixa lateral, as 3), `side_ornament_wave` (ornamento lateral), `mural_lightning` (raios),
  `mural_waves` (sol e ondas), `roof_torii_ornament` (ornamento do baú), `rear_lamp_cluster`, `rear_tail_bar_dx` (lanternas
  traseiras, as 2), `mudflap_designed` (para-barro), `rear_ornament_metal` (ornamento traseiro). Encaixes que ficaram vazios
  e saem da garagem: `front_ornament`, `side_trim`, `side_box`, `side_ornament`, `body_ornament`, `rear_lamps`, `mudflaps`,
  `rear_ornament`. Mecanismo da T-215 (`RetiredParts`): `.tres`, `.glb`, entradas do `catalog.json`, nomes em pt-BR e
  miniaturas FICAM (preço do reembolso, saves antigos, rede). A gueixa de fábrica (`mural_geisha_pinkbox`) fica.
- **Reembolso (P1 a)**: na migração do perfil (`GameState._retire_old_parts`, também no servidor), preço CHEIO de cada peça
  retirada; a peça sai de `owned`, `part_style`, da montagem em uso e das montagens guardadas de cada cabine/carga (`builds`);
  os modelos salvos continuam com ela e a listam como "saiu do jogo". Com o modo de teste ligado (T-268) o reembolso vai para
  `money_real` (o dinheiro de verdade; senão sumiria ao desligar). Aviso único na garagem: "Algumas peças antigas saíram do
  jogo: devolvemos o preço cheio, ¥…". `SAVE_VERSION` continua 1. Perfil real do Marco (cópia): saem a caixa de ferramentas e
  os frisos laterais (não estavam instalados), +¥15.000 no dinheiro de verdade.
- **Compatibilidade real (P19)**: regra única em `PartRules` (`scripts/data/part_rules.gd`): peça de fábrica só no modelo
  dela; listas novas `PartDef.fit_cabs`/`fit_bodies` (vazias = todos; prontas para as grades por família e outras peças das
  etapas seguintes; nenhuma peça usa ainda); peça da oficina só com o encaixe medido no caminhão. `GameState.can_buy` e
  `can_install` recusam peça que não cabe no caminhão ATUAL com motivo em pt-BR ("só para baú fechado", "a cabine americana
  não tem lugar para a buzina", "não cabe neste caminhão", "só no …"); o servidor roda o mesmo código e manda o motivo no
  `s_error` ("ação recusada: buy_part rocket_round (só para baú fechado)"). Peça já comprada que não cabe continua do jogador,
  guardada na montagem, sem aparecer nem contar (sem reembolso). Peças clássicas sem lista continuam cabendo em todos.
- **Grade × frisos frontais (P9 a)**: `PartRules.EXCLUSIVE`; instalar a grade tira os frisos e vice-versa (o outro continua
  comprado), no `GameState.install` (= servidor), na prévia da garagem, nas contas da ficha e ao carregar modelo salvo (os
  frisos vão para "O que falta" com o motivo "não vai junto com a grade"). Perfil antigo com os dois: fica a GRADE.
- **Bots e rivais (P7 a)**: bots ganham viseira sempre (6 modelos leves), deque em 2 de 3 (5 modelos leves) e o contorno de
  LED do baú (teto + 2 lados) em 1 de 2; rivais ganham viseira (+ deque e contorno no Trovão Rosa, deque na montanha). Bots e
  rivais só levam o que cabe no caminhão deles (antes um foguete sorteado numa caçamba não aparecia mas pesava). Sem mudar
  preço, economia nem fórmula; as peças novas pesam 35–55 kg (contorno 12 kg cada): os bots ficam ~40–150 kg mais pesados.
- **Rede: protocolo 25** (descritor e massa dos bots mudaram; servidor recusa compra/instalação que não cabe; migração com
  reembolso). Precisa APK novo para o celular.
- **Não mudou**: preços, Fama, física, encaixes (`truck/sockets`), `.glb`, `SAVE_VERSION`.

## 2026-10-30 · T-272 etapa 4a · Frente: grades por família de cabine, extensões, faróis auxiliares, frisos e LED do retrovisor

- **Pedido do Marco** (docx, imagens 4, 5 e 6 + texto): mais extensões do para-choque que combinem; grade que encaixe e
  combine com cada caminhão; frisos frontais melhor desenhados (exclusivos com a grade, já feito na etapa 3); faróis
  auxiliares que encaixem no para-choque e mais modelos; retrovisores iguais, com opção de LED. Aplicadas as ★ P13 (a), P14 (a)
  e P15 (a).
- **Grades por família (P15 a)**: `PartDef.fit_cabs` (etapa 3) preenchido. Japonesas (chata, JAC, curta, Canter): as 3 da
  T-234 + a clássica com moldura. Americana: a clássica americana (`kw_grille`) + **nova** `grille_rad_chrome` (radiador
  cromado alto com LED). Planas HAYATE (plana larga e de 4 faróis): **novas** `grille_panel_louver` (lâminas cromadas) e
  `grille_panel_neon` (colmeia e neon) — largas e baixas, cobrem o painel da grade de fábrica acima dos faróis (antes a caixa da
  grade ficava entre os faróis, estreita e alta: a "colmeia" da imagem 5 não combinava). Encaixe `grille` das HAYATE medido
  pelo painel de fábrica (`t272_measure.grille_panel`, luzes achadas por raios; `family: "panel"`). Motivo novo na loja:
  "feita para outra cabine" (`reason.unfit_cab`). As grades largas/radiador não têm a opção de adesivo na lataria (a faixa
  cruzaria a grade). Bots nas HAYATE/americana sorteiam a grade da família (`TruckConfig.BOT_GRILLE_FAMILY`).
- **Extensão do para-choque (imagem 4)**: o "Lábio do para-choque" (mesmo id e preço) foi refeito + 4 novas
  (`lip_checker_step`, `lip_neon_splitter`, `lip_led_wing`, `lip_gold_bar`). A forma é feita NO JOGO (`FrontFit`, fit "lip"):
  um perfil (catálogo `lip.profile`) estendido ao longo do fundo da frente do para-choque INSTALADO — o de fábrica (grade de
  raios medida no Blender, encaixe `front_lip.face`) ou a peça da oficina montada (medida no jogo, `BumperFace`) —, costas no
  ponto mais à frente de cada coluna (não entra nem flutua), só onde o para-choque chega ao fundo, nunca abaixo de 0,14 m.
  Por isso uma só peça serve em todas as cabines e com todos os para-choques (não precisou um modelo por cabine).
- **Faróis auxiliares (imagem 6, P14 a)**: o "Par de faróis auxiliares" (mesmo id e preço) foi refeito + 4 novos
  (`aux_square_pair`, `aux_twin_round`, `aux_led_bar`, `aux_cannon`), presos por um suporte na frente do para-choque
  instalado, num lugar plano, sem luz da peça e abaixo do farol da cabine (`FrontShape.aux_spot`), inclinados como a frente;
  distância entre os dois = espelho. **Só nos para-choques com lugar**: catálogo `aux_room` = cabines com lugar
  (`tools_dev/front_t272.gd` + `tools/apply_aux_room_t272.py`): simples de fábrica `fb_basic` (chata e americana; nas outras
  cabines ele fica na frente do farol), americano `kw_bumper` (chata, americana), cromado liso, caixa alta com degraus e
  cromado envolvente (todas); os de leque, caixas de lâmpadas, deques e os grandes de painéis de luz já têm luzes = sem lugar.
  Sem para-choque comprado: a mesma conta no para-choque de fábrica (plana larga/4 faróis: os faróis de neblina dela ocupam o
  lugar). A loja mostra "o para-choque instalado não tem lugar para os faróis auxiliares"; trocar para um para-choque sem lugar
  tira os faróis da montagem (continuam comprados, a ficha avisa antes); o servidor recusa pela mesma regra.
- **Frisos frontais**: os "Frisos frontais" (mesmo id e preço) refeitos + 2 novos (`trim_chrome_triple`, `trim_led_band`).
  Linhas medidas por raios na CHAPA da frente da cabine entre o para-choque e o para-brisa (`t272_measure.trim_lines`: só
  chapa pintada, reta, simétrica, 3 cm longe das luzes; as luzinhas da sobrancelha que o jogo tira não contam); o friso
  acompanha a curva da chapa (`FrontFit`, fit "trim"). **Americana: sem frisos** (o capô não tem chapa reta de frente; a loja
  diz "esta cabine não tem chapa livre para os frisos"). Exclusividade grade × frisos (etapa 3) vale para as peças novas.
- **LED do retrovisor (P13 a)**: as 6 hastes aprovadas NÃO mudaram; opção "Com LED" no cartão da peça comprada (DECORAÇÃO >
  ficha da haste): LEDs na costa da cabeça do espelho e ao longo do braço de cima (`accessories/mirror_t233/<id>_led.glb`,
  `MirrorLed`), cor = a cor de LED da peça (separada da estrutura), acendem à noite e apagam quebrados. **Preço (PROPOSTA):
  ¥4.000 uma vez**; depois liga/desliga de graça. Estilo `ledopt`, ação de rede `set_part_ledopt`.
- **Preços das peças novas (PROPOSTA, nas faixas da REFERENCIA_PECAS §18)**: grades 20–22 mil (Fama 20); extensões 19–26 mil
  (Fama 20); faróis 16–22 mil (Fama 20); frisos 8 e 12 mil (livres). Pesos 25–120 kg (faixa das atuais). Os 3 ids refeitos
  mantêm preço, peso e destaque.
- **Encaixes**: `build_sockets.py` rodado UMA vez; diff conferido: mudaram só `front_lip`/`aux_lights` (novos, todos os 56),
  `front_trim` (novo, menos americana), `grille` das 18 combinações HAYATE e a isenção da grade nas zonas `front_lamp_*` das
  HAYATE (a zona engloba a sobrancelha de luzinhas, que o jogo tira; o painel fica fora das luzes reais por raios).
- **Rede: protocolo 26** (peças novas no catálogo do servidor, regra dos faróis, ação `set_part_ledopt`, grade dos bots).
- **Não mudou**: física e fórmulas, preços existentes, economia, `SAVE_VERSION`, deque/contorno/escapamento/escada/
  para-lamas/degraus (4b), rodas, traseira, carrocerias. Arquivos antigos dos 3 ids refeitos ficam no projeto (não apagados).

## 2026-10-30 · T-272 etapa 4b · Teto e laterais: deque nas HAYATE, contorno de LED grande, escada, escapamentos, para-lamas por eixo e degraus com LED

- **Pedido do Marco** (docx, imagens 7, 8 e 9 + texto): deque frontal certo nas cabines planas (sem espaço sobrando
  atrás); contorno do baú/teto mais evidente, LEDs maiores e vários modelos; escapamentos iguais com LED/luz maior;
  escada com o topo maior passando da cabine; para-lamas refeitos, vários modelos (alguns com LED), certos para cada
  carga e número de rodas; degraus aprovados + versões com LED. Aplicadas as ★ P10 (a), P11 e P13 (peças novas).
- **Deque (P10 a)**: só nas cabines com teto fundo (planas HAYATE: ~1,7 m de teto vazio atrás do deque) o deque ESTICA
  PARA TRÁS até o fim do teto (`DeckTail`, nó `SEAT_tail`): plataforma na largura do deque e na cor da peça, assentada no
  teto pela grade de raios, friso no alto e LEDs na lateral quando o deque tem LED. Regra: teto livre atrás do deque
  ≥ 0,60 m (as outras cabines já ocupam o teto). O vão entre a cabine e a carga (~0,25 m, onde ficam os escapamentos)
  continua. O encaixe `andon` não mudou (a caixa dele já ia até o fim do teto). Os 17 deques e o 2º nível não mudaram.
- **Contorno do baú (imagem 9)**: faixas novas de 6 cm (antes 2,5 cm), inteiras dentro da face (não passam da quina) e
  medidas só com as luzes que ficam no caminhão limpo (`t272b_measure.functional_lamps`: as luzinhas e marcadores que o
  jogo tira não cortam mais o contorno), encaixe `box_light_*` com `strip_w`/`strip_t`. As faixas antigas continuam
  medidas para as pinturas e o foguete. "Contorno de luz" (mesmos ids e preço) refeito com traços de LED de 4 × 22 cm
  (antes 1,6 × 14 cm) + 3 modelos novos em cada lado (direita, esquerda, teto): lâmpadas grandes em copo cromado, blocos
  de LED entre frisos e neon contínuo em canal cromado (módulos de 45 cm). LED/neon com a cor da luz separada.
- **Foguete**: a faixa dele agora fica por dentro do contorno grande do teto (encolhe ~3–4 cm na largura e, em 7
  caminhões, alguns cm no comprimento). Mesmos ids e preços.
- **Escapamentos**: os 3 modelos aprovados não mudaram de forma; neon da ponta mais grosso + 2º anel e fendas do protetor
  acesas (chaminé dupla), fendas âmbar 50% maiores (chaminé em J), discos acesos maiores + anel de neon (saída tripla).
- **Escada (P11)**: trilho 0,30 m acima do teto (antes 0,10) e caixa de LED de 0,24 m (antes 0,16; LEDs maiores),
  respeitando o deque (onde o deque passa por cima, como na JAC e nas planas, a escada para embaixo dele, como antes). Na
  quina da carga (americana e Canter) a escada voltou a 0,34 m em todos os 9 caminhões com lugar (antes 0,20–0,22 nos
  baús com fileiras de luzinhas); se a cabeceira da carga não deixa o trilho subir 0,30 m (graneleira), tenta 0,20 e
  0,10. Tanque com americana continua sem escada.
- **Para-lamas (imagem 8)**: UM para-lama por eixo de trás e por lado, lido do caminhão real por raios
  (`t272b_measure.fenders`, encaixe `fenders_r/l`): leve 1, médio/graneleira/homenagens 2, longo 3, Canter 1; centro e
  raio de cada pneu, largura do rodado de fora e, a cada 5°, o espaço até o fundo da carga, chassi, tanque e para-barro.
  O arco é feito no jogo (`FenderFit`, como a saia da T-265): lado de dentro a 4,5 cm do pneu, espessura que encolhe onde
  o espaço aperta e arco que para antes do que estiver no caminho (no alto ele entra embaixo do fundo da carga, como o
  de fábrica); nunca entre rodas erradas; por dentro da saia lateral (as duas cabem juntas). O para-lama de FÁBRICA some
  quando há um novo (`FenderFit.stock_rings` + `FrameFit.hide_stock`) e volta quando o novo sai. "Extensão de para-lama"
  (mesmo id e preço) refeito como "Para-lama em arco com friso" + 4 novos: cromado com nervuras, com pontos de LED, com
  linha de neon e xadrez com LED. Antes era uma peça clássica num ponto fixo do baú médio.
- **Degraus (P13)**: os 3 aprovados não mudaram; 2 novos com LED que acompanha cada degrau (`step_metal_led`,
  `kw_steps_led`: o modelo aprovado + fileira de LED na borda de fora de cada pisada, cor do LED escolhida na garagem).
  Ficam no mesmo ponto dos aprovados (clássicos).
- **Preços (PROPOSTA, faixas da REFERENCIA_PECAS §18)**: contornos novos ¥9.000–11.000 por lado (Fama 0/20), para-lamas
  novos ¥18.000–26.000 (Fama 20), degraus com LED ¥7.000 e ¥18.000. Pesos nas faixas das atuais (contorno 13–15 kg,
  para-lama 100–120 kg, degraus 38/63 kg). Os ids refeitos mantêm preço, peso e destaque.
- **Encaixes**: `build_sockets.py` rodado UMA vez (56); diff por campo: mudaram só `box_light_*` (32 baús fechados),
  `fenders_r/l` (novos, 56), `ladder_r/l` (altura; largura/lugar nos 10 da quina), `rocket_r/l` (faixa/ponta) e a
  isenção `fenders` nas zonas das rodas (o teste confere cada vértice fora do cilindro do pneu). `.surf.json` iguais.
- **Rede**: protocolo continua **26** (sem ação nova; peças novas só aparecem para quem tem o cliente novo; ids refeitos
  com o mesmo peso). **Não mudou**: física, fórmulas, economia, preços existentes, rodas, traseira, carrocerias.

## T-276 — Vozes dos rivais e botão de voz do jogador (2026-10-30)

- **Catálogo de vozes (ajuste do Marco no meio da tarefa)**: em vez de 5 vozes fixas, **11 vozes** = 5 arquétipos ×
  gênero × idade, todas em **japonês** e com timbres bem diferentes: yankii (`yankii_m35` grave rouco, `yankii_m20`
  tenor rasgado, `yankii_f22` garota yankii rouca), educado frio (`reigi_m30`, `reigi_f32`, tudo em keigo), debochado
  (`kozo_m19`, `kozo_f18`, riem muito), veterano (`oyaji_m60`, `oyaji_f60`), durão/durona (`anego_f30` onee-san,
  `aniki_m40`). Cada voz tem id, gênero, idade, arquétipo, timbre (pt), prompt de Voice Design (inglês) e as 24 falas do
  perfil (6 das 30 não combinam com a personalidade). Dados em `game/data/voices/` (gerados por
  `tools/gen_voice_data_t276.py`).
- **Texto por gênero**: cada fala tem o registro masculino (base) e o feminino de mulher durona (atashi, imperativo
  -na, finais wa/yo: ex. 19 「俺の道だ」 → 「あたしの道だ」); a voz educada (homem e mulher) tem o texto todo em keigo
  (ex. 09 「くたばってください」). A legenda (pt) segue o texto da voz. 26: kanji 今度は para bater com o romaji "kondo wa".
- **1ª leva (72 arquivos)**: `yankii_m35`, `anego_f30`, `oyaji_m60` (2 homens + 1 mulher, timbres bem distintos), que
  cobrem os rivais da campanha. **Proposta para o Marco**: Dragão de Aço (viaduto) = `yankii_m35`, Trovão Rosa (litoral)
  = `anego_f30`, Imperador da Estrada (montanha, chefe) = `oyaji_m60`, Lua Cromada (sem rota hoje) = `reigi_m30`; bots
  da corrida rápida/online = sorteio pela semente entre todas. **Jogador começa com `yankii_m35`** (troca na garagem,
  MECÂNICA > BUZINA > VOZ DO PILOTO): na rota do viaduto ele e o rival usam a mesma voz até o Marco escolher outra.
- **Gatilhos** (a coluna "Quando toca" virou eventos da simulação, `VoiceTriggers`): 22 gatilhos; chance de cada um em
  `game/data/voices/voice_rules.tres`. Só os bots falam sozinhos; o jogador fala pelo botão. Rival só fala a até 220 m
  de um humano. Sem falas de estado nos primeiros 4 s (largada lado a lado).
- **Regras**: 1 fala por rival a cada 8 s; 1 fala no ar (a mais intensa ganha; largada/vitória/derrota esperam até 1,5 s);
  o canal fica ocupado pela duração alvo da fala + 0,35 s; ninguém repete a fala anterior. Botão do jogador: 4 s de
  recarga, corta a fala de um rival (não a de outro humano); provoca o rival mais perto (até 90 m): 6 s de mau humor
  (mais falas, as mais fortes, e o bot abre o duelo com certeza: `BotDriver.provoke`) e 55% de chance de revide (espera
  a recarga do rival).
- **"Falas fortes" desligado** = só as falas não marcadas como fortes: educadas (E), respeito (R) **e confiantes (C:
  15, 17, 20, 28, 30)**, porque não ofendem e sem elas largada/ultrapassagem ficariam mudas. É um campo `strong` em cada
  `line_XX.tres`: se o Marco quiser só E e R, é só marcar as C como fortes.
- **Rede (protocolo 27)**: nunca áudio. O servidor roda o diretor (semente da sala) e manda o evento
  `{"type": "voice", truck, line, voice, trigger, dur}` no `s_events`; o botão é a mensagem `c_voice(slot)`; o descritor
  leva `voice`. Cada cliente filtra "Falas fortes" sozinho (troca a fala por uma leve do mesmo gatilho). A fala da
  abertura cheia é calculada em cada cliente pela semente (todos ouvem a mesma).
- **Som**: barramento "Voice" (volume próprio em Opções > Áudio > Volume das vozes), "VoiceRadio" (rival a mais de 70 m:
  faixa estreita + leve saturação), "VoiceTunnel" (eco curto no túnel); motor e música abaixam 7 dB durante a fala (T-463: agora no máximo 4 dB, voltando em 0,25 s; ver a entrada T-463).
  Sem arquivo = legenda e silêncio. Legenda: Português (padrão), + romaji, + japonês e romaji, ou desligada.
- **Botão no celular**: VOZ entre a buzina e o olho, um pouco acima (nem a área de toque encosta em nenhum botão em nenhuma escala); toque curto =
  provocação padrão da voz; segurar 0,32 s abre a roda (cima provocar, direita educado, esquerda agradecer, baixo xingar),
  desliza e solta. PC: V (segurar + 1–4).

## T-272 etapa 5 — rodas que "deformavam" girando (2026-10-30)

- **Causa confirmada pela sonda** (`tools_dev/probe_wheels_t272.gd`, 55 combinações × pneu + 6 peças de roda, 8 ângulos ×
  parado/esterçando/carroceria inclinada): a hipótese da auditoria (escala desigual da cabine JAC/Canter) **não se
  confirmou**: a base global de toda roda e peça fica ortonormal girando (maior |cos| entre eixos 2e-7, razão entre eixos
  1,0000002), pivô do pneu no centro (0,0 mm) e eixo reto (0,00°); a escala 0,95 × 0,88 da JAC é só da malha da cabine
  e as rodas são nossas (`wheels.make_wheel`). O pneu de fábrica nunca deformou. O que deformava eram as **peças de
  roda** (calotas e rodas da loja):
  1. **Órbita** nas rodas de trás dos caminhões montados pelo kit com a carga esticada até a cabine (`TruckKit._fit_body`
     esticava também os pontos `MOUNT_WHEEL_REAR_*`, mas rodas e eixos ficam): a calota ficava até **213 mm** fora do eixo
     e girava em volta dele. Caçamba 58–213 mm (todas as cabines), tanque/baú de alumínio 17–173 mm, lona/baú rosa com
     JAC/curta 126–141 mm. Corrigido na raiz: `TruckKit.is_axle_mount` (pontos das rodas não esticam; o mesmo no
     `truck_measure.import_truck` do Blender, que não muda nenhum encaixe porque eles não usam esses pontos) e, por
     garantia, `TruckWheels.part_transform` só aproveita do ponto a distância AO LONGO do eixo (no plano da roda a peça
     fica sempre no centro).
  2. **Aros de terceiros fora de forma**: "Rodas de aço cromadas" (`jac_steel_rims`, do JAC 1045) oval ±10 mm
     (717 × 766 mm) e 1,35° torto; "Rodas esportivas" (`fumi_sport_rims`) 5,7 mm fora do centro e 0,46° torto: em todo
     caminhão. Corrigido na malha: `blender/scripts/lib/wheel_round.py` (elipse ajustada ao contorno de fora → círculo
     de mesma área, centro no eixo, aro reto) chamado com `round_wheel=True` em `accessories/thirdparty.py`; as duas
     peças regeradas (`build_accessories.py -- --only fumi_sport_rims,jac_steel_rims`; no catálogo só mudaram as medidas
     do JAC). Depois: elipse ≤ 1,3 mm, torto ≤ 0,07°, fora ≤ 0,6 mm.
- Física, posições dos encaixes e rede não mudam (só visual; protocolo continua o atual). REPORT_ENCAIXE igual (7317/7317).
- **Não é deformação de malha e ficou como está** (decisão do Marco se incomodar): em velocidade alta os raios das
  calotas podem parecer parados ou girando para trás (efeito estroboscópico: a 100 km/h a roda dá ~55° por quadro a
  60 FPS); no PC Ultra o FSR2 (antisserrilhado temporal) pode borrar os raios girando. Solução possível: disco borrado
  acima de X km/h.

## T-277 — Vozes geradas no ElevenLabs: como foram criadas (2026-10-31, etapa 1 = amostras; aguardando o OK do Marco)

- **Autorização**: o Marco autorizou o Claude a usar a conta ElevenLabs dele para criar as vozes e gerar as falas.
  Chave só em `.chaves.env` (nunca impressa nem gravada em outro lugar).
- **Ferramenta**: `tools/gen_voices.py` (Python do sistema, **sem `-I`**, porque usa o numpy do usuário) + `tools/voice_post.py`
  (Blender: decodifica, corta o silêncio, iguala o volume e grava OGG Vorbis; o PC não tem ffmpeg). Lê os textos de
  `docs/audio_vozes.csv`. Reexecutável: `--only`, `--voice`, `--wave`, `--force`, `--takes N`, `--repost` (refaz o corte
  sem gastar créditos), `--check` (duração), `--verify` (transcreve no ElevenLabs para conferir o japonês), `--status`.
- **Vozes = Voice Design** (`eleven_ttv_v3`), uma por voz do jogo, com o `design_prompt` do `VoiceDef`. Os `voice_id`
  (não são segredo) ficam em `game/data/voices/elevenlabs_voices.json`, junto com a prévia escolhida e as medidas.
  - O **texto da prévia é uma fala CALMA no personagem** (5 registros: rude masculino/feminino, veterano m/f, educado em
    keigo), não os gritos: na primeira tentativa, com o texto só de gritos, as 3 prévias do yankii saíram agudas
    (250–370 Hz) e com o idioma detectado errado ("wuu"). A voz salva herda o jeito da prévia; os gritos vêm depois,
    pelas marcações do v3 em cada fala. Essa voz errada foi apagada no ElevenLabs.
  - Escolha automática entre as 3 prévias pelo tom (F0 mediano por YIN, alvo por idade/gênero; yankii e veteranos
    preferem voz mais áspera). `--pick N` troca.
  - Prévias escolhidas: yankii_m35 130 Hz, oyaji_m60 112 Hz, anego_f30 205 Hz (todas detectadas como japonês).
- **Falas**: `eleven_v3` (aceita as marcações `[shouting]`, `[firmly]`, `[sighs]`...), `language_code` = `ja`,
  stability 0,5 (Natural), saída `mp3_44100_192` (o plano Creator não libera PCM 44,1 kHz) → OGG mono 44,1 kHz, 80 kb/s,
  silêncio cortado (25 ms antes, 70 ms depois), volume das partes faladas a −17 dBFS RMS, pico até −1 dBFS.
  Semente fixa por fala e tomada (repetível no que o ElevenLabs permite). Com `--takes N` fica a tomada dentro de
  0,6–2,5 s mais perto da duração alvo. Tomadas brutas em `audio_src/voices/` (fora do Git).
  - O v3 às vezes deixa uma rajada curta (respiração ou borda do MP3) colada no fim do arquivo, depois de uma pausa:
    o corte ignora isso (senão sobravam até 0,6 s de silêncio).
- Existe também o `eleven_v4` (mesmo custo por caractere, lançado em setembro de 2026). Ficou o v3 porque é o que
  `AUDIO_VOZES.md` pede e as marcações foram escritas para ele. Trocar é `--model eleven_v4` (decisão do Marco).
- Créditos (plano Creator, 131.000 por mês): ~1 crédito por caractere do texto. Voice Design ~100–130 por voz. Amostras
  (9 falas) ~150. A transcrição de conferência não apareceu no contador.

## T-278 — Leva 1 aprovada + 2 vozes novas: mulher sensual e homem "estrada gritando" (2026-10-31)

- O Marco ouviu e **aprovou** yankii_m35, anego_f30 e oyaji_m60. Sem escolha dele de tomadas/modelo: vale o recomendado
  (v3, 2 tomadas por fala, fica a de melhor duração).
- Pedido dele: "uma das vozes de mulher mais sexy e dos homens algumas meio estrada, gritando". Para não criar id nem
  mexer nos rivais, foram **redesenhadas duas vozes do catálogo que ainda não tinham áudio** (prompt e timbre mudados na
  fonte `tools/gen_voice_data_t276.py`, `.tres` e `AUDIO_VOZES.md`/CSV regerados):
  - **reigi_f32** (educada, 32 anos) → contralto baixo, rouco e aveludado, sensual e provocante, onee-san sedutora em
    keigo lento; nada explícito. Escolhida porque é adulta, fala keigo com ironia (fala 16 "ふふ、いい気味ですね") e
    não é rival de ninguém. kozo_f18 foi descartada (18 anos); anego_f30 já estava aprovada.
  - **aniki_m40** (durão, 40 anos) → caminhoneiro de estrada, voz rasgada de tanto gritar, fala alto como por cima do
    motor e do vento. Diferente do yankii_m35 (briguento rápido) e do oyaji_m60 (grave e calmo).
  - O texto falado das falas não mudou. Muda só a marcação v3 enviada ao ElevenLabs, pelo `tag_map` de cada voz em
    `game/data/voices/elevenlabs_voices.json`: reigi_f32 coldly→seductively, sarcastic→teasing, politely→softly,
    confident→sultry; aniki_m40 shouting→shouting hoarsely, confident/politely→loudly, excited→shouting,
    mockingly→shouting mockingly. As duas com speed 1,1 (no v3 quase não muda a duração).
  - Prévias do Voice Design com texto próprio: sensual em keigo e "falando alto por cima do motor" em frases inteiras
    (prévia só de gritos dá idioma errado, ver T-277). Escolhidas: reigi_f32 161 Hz, aniki_m40 151 Hz e a mais áspera
    das 3 (0,100); todas em japonês.
- `take_picks` no json: tomada escolhida à mão (vale no `--repost`). yankii_m35_09 くたばれ = tomada 3, a 1ª transcrita
  em japonês (t1 tinha saído "그때 말이야", coreano; t2 "くたぶれ").
- Pós-processo: pausas internas acima de 0,22 s viram 0,16 s (falas lentas cabem melhor na janela, sem mexer na fala).
- A janela 0,6–2,5 s é guia: o diretor segura o canal pela duração ALVO dos dados (`VoiceLineDef.duration`), não pelo
  arquivo; fala um pouco mais longa só pode encostar na próxima. As falas longas gritadas (28, "道を空けろ、デコトラ魂を
  見せてやる！") passam de 2,5 s em várias tomadas.

## T-272 etapa 6 — Traseira: para-choque encostado, placas compráveis e LED da porta de trás (2026-10-31, T-279)

- **Para-choque traseiro sem flutuar (docx imagem 10)**, medido no Blender (`blender/scripts/lib/t272e6_measure.py`,
  encaixe `rear_bumper.rear` nos 56 caminhões): longarinas do chassi (`rails`, onde terminam), o conjunto do para-choque de
  fábrica (`hide_parts`: barra, lanternas e suportes, caixa justa por peça + material) e o fundo da carga (`sill_y`).
  - Peça da oficina e o clássico (`rb_basic`/`rb_chrome`, modelo `rb_decorative`, agora no encaixe medido com
    `align: top_front`): topo ENCOSTADO no fundo da carga (0,6 cm de folga) e frente encostada no que fica do caminhão;
    o conjunto de fábrica some; a longarina continua até a frente da peça (+ chapa de pendurar se a peça fica toda acima
    ou abaixo dela), na cor do chassi (`RearFit`, nós `RB_MOUNT`). Onde algo do caminhão já encosta na peça (escoras
    cromadas da caçamba e da lona verde: `touch`) a longarina não é estendida.
  - Sem peça: o para-choque de fábrica fica; a barra solta dos baús antigos (leve/médio/longo) ganha longarina + chapa de
    pendurar; a dos de homenagem (alumínio, rosa, lona, caçamba) escora curta até o suporte mais perto. Graneleira, tanque
    e Canter já eram presos (sem suporte extra). Peça clássica quebrada que some = o de fábrica volta (sem buraco).
- **Placa de fábrica (retângulo branco) some de vez** (P8, `RearFit.strip_plate`, LODs também; `factory_deco` mantém).
  O retângulo branco "caixa da placa" dos para-choques comprados fica na cor de acabamento da peça quando não há placa
  comprada (nada de placa vazia branca) e volta branco com placa.
- **Categoria Placas (proposta do Claude, conferir)**: 4 molduras × frente/trás = 8 peças. Lugares: `plate_front`
  ("Placa dianteira", vai com a CABINE, P17) e `plate` ("Placa traseira", vai com a CARGA). Modelos: moldura cromada
  (a de trás é a "Placa personalizada" antiga REFEITA, mesmo id `rear_plate_custom`, preço ¥3.000 e peso), moldura de LED
  (¥8.000), moldura de lâmpadas "olho de peixe" (¥12.000, Fama 20) e aba iluminada com asinhas e neon (¥10.000, Fama 20);
  cor das luzes pela garagem como nas outras peças com LED. A placa em si é a japonesa fictícia verde (comercial) de
  sempre (`LicensePlates`/`PlateCatalog`), desenhada dentro da moldura; só aparece com placa comprada.
  - Lugar (`PlateFit` + `TruckPlateSpots`): na caixa da placa do para-choque instalado (frente: da oficina ou o clássico;
    trás: da oficina), a moldura encolhe para caber; sem caixa, na lataria (frente) ou, atrás, na face do para-choque
    clássico, na barra de lanternas de fábrica (procura até 24 cm abaixo) ou pendurada 17 cm abaixo do fundo da carga,
    recolhida 3,5 cm sob a quina, com uma chapa de suporte até o fundo da carga (nunca solta: conferido por raios nas 55
    combinações × 8 placas, `tools_dev/probe_rear_t272.gd`).
  - Pesos/destaque/preços = proposta (faixa das placas: 6–10 kg, Fama +5 a +10). Bots e rivais continuam sem placa (P8).
- **Contorno de LED da porta de trás** (P12 a): os 4 modelos do contorno do baú (luz, lâmpadas grandes, blocos, neon) num
  lugar novo `box_light_rear` ("Contorno da porta de trás", carga), faixa de 6 cm medida por raios nas 4 bordas da face
  de trás, só nos trechos livres (trincos e travas da porta cortam as faixas) e 1,2 cm para dentro das faixas das
  laterais; só baú fechado (graneleira, lona, tanque e caçamba: "só para baú fechado"). Preços proposta ¥5.000–9.000
  (o contorno é menor que o das laterais).
- **Rede**: protocolo continua **27** (nenhum APK desde o 23; o 27 da T-276 ainda não saiu). Peças novas mudam massa e
  descritor: cliente e servidor precisam do mesmo catálogo (o APK novo leva).
- **Encaixes regerados uma vez** (`build_sockets.py`, 56 JSON): só mudaram `rear_bumper` (ponto/caixa + `rear`),
  `box_light_rear` (novo, 32 baús fechados), `plate_front`/`plate_rear` (novos) e isenções das zonas `blinker_rear_*`,
  `rear_plate`, `front_plate`, `rear_doors`; `.surf.json` iguais.
- Não é placa: o retângulo branco na porta de trás do Canter é do modelo da cabine/baú (não foi tirado).

## 2026-11-03 · Respostas do Marco (vozes, placas, pedidos novos)
- **Vozes**: `reigi_f32` (sensual) REPROVADA ("ficou estranho"): refazer como voz feminina adulta calma, sem sensual. Rival não usa voz sensual (Lua Cromada/Trovão Rosa ficam como estão). `aniki_m40`: o Marco não comentou; não gerar as 42 falas até ele ouvir e aprovar as duas. Falas acima de 2,5 s: gravar a duração real nos dados (decisão do coordenador: é o que o diretor de falas já usa e evita sobreposição).
- **Placas (T-279)**: modelos, preços e pesos APROVADOS (deixam de ser proposta). Placa do tanque: ir para a LATERAL (o Marco escreveu "aprovo" à opção de levar para a lateral).
- **Pedidos novos**: (1) faróis auxiliares não aparecem no para-choque dianteiro trocado e devem encaixar nas estruturas dele; (2) segunda parte do teto com baú ou cilindro: ver antes de comprar com miniatura, escolher por cima ou por baixo; (3) seguir a sequência do prompt T-272 (etapa 8).

## T-280 — reigi_f32 refeita calma e duração real das falas (2026-11-03)

- **reigi_f32 nova** (a sensual da T-278 foi reprovada: "ficou estranho"): mulher de 32 anos, voz clara e serena, CALMA,
  FIRME e educada, keigo impecável em ritmo constante; o prompt pede "not breathy, not whispery, not flirtatious, not
  seductive". Mesmo id, mesmo arquétipo (educado) e mesmos textos em keigo; mudam timbre/prompt na fonte
  `tools/gen_voice_data_t276.py` (+ .tres e AUDIO_VOZES.md/CSV regerados).
  - Prévia do Voice Design com texto próprio calmo em keigo (`calm_polite_f` em `tools/gen_voices.py`), sem bônus de voz
    áspera, alvo de tom 195 Hz (nem grave/esfumaçada nem de menina). Escolhida a prévia 2 (207 Hz, japonês). A voz
    sensual foi apagada no ElevenLabs; os brutos/prévias dela foram guardados (não apagados) em
    `audio_src/voices/_reprovadas_t280/` (fora do Git). As 3 amostras dela no jogo foram SUBSTITUÍDAS pelas novas.
  - Marcações do v3 trocadas só no envio (`tag_map` no `elevenlabs_voices.json`): coldly→firmly, sarcastic→calmly,
    laughs→softly, confident→politely; sem `speed` (velocidade natural).
  - Só as 3 amostras (16, 29, 30; 2 tomadas, fica a de melhor duração): 1,65 s, 0,99 s e 2,08 s; transcrição Scribe em
    japonês igual ao texto (na 16 o "ふふ" sai como respiração, não como palavra). aniki_m40 e as 42 falas que faltam das
    duas vozes: NÃO geradas (esperam o Marco ouvir e aprovar).
  - reigi_f32 não é voz de nenhum rival (rivais: oyaji_m60, anego_f30, reigi_m30, yankii_m35); aparece só no sorteio de
    bots, na garagem (voz do piloto) e na cena de teste.
- **Duração real nos dados** (decisão do coordenador, 2026-11-03): `python tools/gen_voices.py --durations` mede todos os
  .ogg (Blender, sem créditos), grava `game/data/voices/audio_durations.json` e roda `gen_voice_data_t276.py`, que põe
  `audio_durations` em cada `VoiceDef`. `VoiceBank.duration` = maior entre a duração alvo e a real; o diretor segura o canal
  por ela (+ 0,35 s de folga). A medição mostrou que **72 dos 78 arquivos** passam do alvo (não só as 14 acima de 2,5 s;
  ex.: yankii_m35_10 alvo 0,7 s, real 1,20 s), por isso a regra vale para todas: com só as 14, as outras ainda encostariam
  na fala seguinte. O alvo (`VoiceLineDef.duration`) não mudou e continua sendo o guia de geração (0,6–2,5 s).
  - Acima de 2,5 s (15 = as 14 da leva 1 + a amostra aniki_m40_28): oyaji_m60_26 3,59; aniki_m40_28 3,54; oyaji_m60_28
    3,53; yankii_m35_16 3,48; yankii_m35_28 3,19; anego_f30_28 3,05; anego_f30_26 2,90; yankii_m35_17 2,78;
    oyaji_m60_17 2,73; yankii_m35_23 2,68; oyaji_m60_23 2,62; oyaji_m60_14 2,59; yankii_m35_15 2,55; yankii_m35_27 2,52;
    anego_f30_23 2,51 s.
  - Rede: o evento `voice` já leva `dur` decidido pelo servidor; protocolo continua 27 (cliente antigo só mostra a
    legenda pela duração antiga).
- Créditos: 68.220 → 68.404 usados de 131.000 (T-280 gastou 184: Voice Design 115 + 6 tomadas 69; transcrição não conta). Livres 62.596.

## 2026-11-03 · T-281 · Faróis auxiliares em QUALQUER para-choque da frente + placa do tanque na lateral

- **Pedido do Marco**: "os faróis adicionais não aparecem no para-choque dianteiro quando modificamos, e esses faróis devem
  encaixar também nessas estruturas". **Causa real** (reproduzida nas 7 cabines × 18 para-choques, `bash tools/capture_t281.sh
  antes`): não era a ordem de montagem nem a prévia; era a REGRA da etapa 4a (P14 a). O catálogo (`aux_room`) só dava lugar a
  5 para-choques "de frente lisa" (filtro de desenho `ROOM_DESIGN`) e, mesmo neles, o simples de fábrica `fb_basic` (que TODO
  perfil tem) e o americano só tinham lugar na chata e na americana. Resultado: em 106 das 133 combinações (com o de fábrica; só 27 tinham lugar)
  a loja dizia NÃO CABE e, ao trocar o para-choque, `PartRules.drop_dependents` tirava os faróis da montagem (sumiam).
- **P14 revista (cobre o máximo, sem mudar o design)**: a regra de desenho saiu; vale a medida no jogo. Os faróis procuram
  lugar no para-choque INSTALADO, nesta ordem (`FrontShape.aux_place`):
  1. **frente** com folga, plana e sem luz da peça (como na 4a; agora também nos de leque, caixas de lâmpadas e deques, entre
     as luzes deles);
  2. **pendurados embaixo** do para-choque por uma alça até o fundo dele (para-choque alto: o simples/americano nas cabines de
     farol baixo, o de fábrica da JAC/curta/planas/Canter, os de deque na chata);
  3. **frente apertada**: folga mínima, farol até 6,5 cm de raio e janela redonda (para-choques grandes cheios de painéis de luz
     que só deixam uma faixa de estrutura, ex. torre na chata);
  4. **em pé em cima** do para-choque, por dentro dos faróis da cabine (os grandes de deque/painéis nas cabines baixas).
  Resultado: os 18 para-choques têm lugar nas 7 cabines (126/126) e o de fábrica também (7/7). Trocar o para-choque não tira
  mais os faróis.
- **Extensão do para-choque + faróis**: a extensão montada conta como parte da frente (medida junto, `BumperFace.with_overlay`):
  os faróis nunca entram nela. Único caso sem lugar: extensão no para-choque DE FÁBRICA das planas HAYATE (as 5 extensões) e
  do Canter (3 das 5) — a loja diz "com a extensão no para-choque de fábrica desta cabine não sobra lugar para os faróis
  auxiliares (compre um para-choque)" (`reason.unfit_bumper_lip`, catálogo `aux_stock_block` da extensão; o servidor usa a mesma
  regra; instalar a extensão nesse caso tira os faróis, que continuam comprados; a ficha avisa).
- **Placa do tanque na LATERAL** (aprovado pelo Marco em 2026-11-03): sem para-choque traseiro comprado, a placa pendurada do
  tanque saiu do meio (ficava atrás da lanterna vermelha do pino) para o lado esquerdo, ao lado da escada
  (`TruckPlateSpots.HANG_X`); continua presa (sonda `probe_rear_t272` 48/48 nos tanques). **Placas da T-279: modelos, preços e
  pesos APROVADOS** (deixam de ser proposta).
- **Rede**: protocolo continua **27** (nenhum APK saiu com o 27; a regra mudou só no catálogo e no `PartRules`, que o servidor
  roda igual). Física, preços, pesos e peças não mudaram (os faróis são as mesmas 5 peças).

## 2026-11-03 · T-282 · Segunda parte do teto (baú ou cilindro), POR CIMA ou POR BAIXO do deque, vista antes de comprar

- **Pedido do Marco**: "precisamos colocar a segunda parte do teto com baú ou cilindro; precisamos VER antes de comprar e ter
  fotinha (miniatura) do item; podemos escolher se vai por cima ou por baixo".
- **Leitura adotada (conferir com o Marco)**: a "segunda parte" é o 2º nível do teto da cabine, junto do deque (o teto livre
  atrás do deque é curto em quase todas as cabines: 3–47 cm, só as planas HAYATE têm ~1,7 m). Lugar novo `roof_box`
  ("Segunda parte do teto", DECORAÇÃO > PEÇAS > TETO, vai com a CABINE). **POR CIMA** (padrão) = em cima do deque instalado;
  **POR BAIXO** = a peça no teto e o deque em cima dela. Sem deque: a peça fica no teto, assentada como um deque (nas planas
  HAYATE os baús esticam até o fim do teto, `DeckTail`; os cilindros não). Se a posição pedida não cabe com aquele deque
  (deque que não aceita nada em cima, ou alto demais acima do limite `stack_max_y`), vai na outra; se nenhuma cabe, a loja diz
  "com o deque instalado fica alto demais" (`reason.unfit_stack`; nenhum caso nas 7 cabines com os deques atuais).
  Ocupa o 2º nível do deque: instalar a peça do teto tira a peça de cima do deque (andon_top) e vice-versa (continuam
  compradas). Alternativa, se o Marco quis outra coisa: peça só na parte de TRÁS do teto (atrás do deque), mas só caberia
  nas planas HAYATE.
- **Peças (PROPOSTA de preço/peso, faixa dos deques)**: Baú de teto cromado ¥18.000 (70 kg, Fama livre), Baú de teto com LED
  ¥24.000 (75 kg), Cilindro de teto cromado ¥20.000 (90 kg), Cilindros duplos com LED ¥26.000 (85 kg); Fama sugerida 20 (não trava, decisão 4) nas três
  últimas. Cor L/R e luz como as outras peças da oficina. Modelos em `blender/scripts/build_t282_parts.py` (desenho nosso).
- **Ver antes de comprar**: a ficha da peça mostra POR CIMA / POR BAIXO também para quem ainda não comprou; o botão põe o
  caminhão da garagem em prévia nessa posição (nada gasto) e "COMPRAR E INSTALAR" compra já na posição vista. Miniatura
  no cartão (`tools_dev/make_thumbs_t271.gd`). Comprada, a escolha é grátis e fica salva (`part_style.pos`).
- **Rede: protocolo 28** (lugar e peças novas no descritor e na massa; ação `set_part_pos`). Bots/rivais: sem a peça nova.

## 2026-11-04 · Respostas do Marco: T-282 (leitura e preços) e T-283 (D1–D4)
- **T-282**: "por cima / por baixo" = junto do deque (leitura confirmada). Preços e pesos APROVADOS: ¥18.000 / 24.000 / 20.000 / 26.000; 70 / 75 / 90 / 85 kg (deixam de ser proposta).
- **T-283**: o Marco aceitou todas as recomendadas (★): D1 caçamba tapada/aberta = opção grátis na ficha; D2 murais e pinturas traseiras existentes passam a caber na caçamba; D3 graneleira e lona verde com 3 lugares (direita, esquerda, traseira) com imagem/cor próprias e mural de fábrica como peça grátis removível (como a gueixa); D4 os 4 contornos de LED do baú passam a caber nas cargas abertas.

## 2026-11-04 · T-283 · T-272 etapa 8: caçamba, graneleira e Lona verde (★ D1–D4 aprovadas pelo Marco)

- **Medida (Blender, `blender/scripts/lib/t283_measure.py`)**: raios só na malha da face (caçamba `truck_dump_bed`; tampas da
  graneleira `truck_mural`; tampas da Lona verde `truck_box_alu`): corda, lona pendurada e ferragens ficam na frente da
  pintura. Encaixes regerados (`build_sockets.py`; só os 18 JSON das cargas abertas ganharam chaves, nenhuma outra mudou):
  caçamba `mural_r`/`mural_l` (6,65 × 1,07 m), `rear_paint` (2,45 × 1,10 m) e `dump_cover` (caixa da caçamba); graneleira
  e Lona verde `gate_r`/`gate_l`/`gate_rear` (graneleira 7,9 × 0,68 m, lona 7,9–9,1 × 0,40 m); nas três `box_light_r`/
  `box_light_l`/`box_light_rear` (faixas de cima e de baixo de cada face; na americana começam atrás da escada da quina).
  O tanque continua sem nada disso.
- **D1 caçamba tapada/aberta**: peça GRÁTIS "Caçamba tapada (lona preta)" (lugar "Lona da caçamba", DECORAÇÃO > TRASEIRA, só
  na caçamba): instalada = lona preta esticada por cima, rolo da lona na frente, abas e cintas (feita no jogo, `DumpCover`);
  removida = aberta. Só visual (peso 25 kg da lona como as peças; carga/contratos iguais).
- **D2**: os murais e pinturas da traseira que já existem cabem na caçamba (mesmas peças e preços; a arte recorta para a
  chapa; área mínima da traseira 2,5 m²).
- **D3**: graneleira e Lona verde com 3 lugares "Tampa direita / esquerda / traseira" (LATERAIS e TRASEIRA), cada um com uma
  peça grátis cuja ficha escolhe a imagem: cor lisa (cores L/R), mural de fábrica (só graneleira) ou qualquer mural (tampas
  dos lados: a arte daquele lado) / pintura da traseira (tampa de trás) que o jogador TEM (comprar mural na graneleira é
  permitido; instalar o mural do baú nela diz "nesta carga a imagem vai nas Tampas"). O mural de fábrica da graneleira (sol,
  montanha e ondas) volta como as 3 tampas de fábrica, grátis, instaladas e removíveis (como a gueixa; migração uma vez,
  `factory_granted_t283`). A cobertura de lona não muda.
- **D4**: os 4 contornos de LED do baú (luz, lâmpadas, blocos, neon; lados e porta de trás) cabem nas 3 cargas abertas
  (mesmos ids e preços). Bots dessas cargas podem sortear contorno (só os que cabem).
- **Rede: protocolo 29** (lugares/peças novas, estilo `img`, ação `set_part_img`).

## 2026-11-04 · T-288 · T-192b (Gleditsias adultas e retrato do duelo) e proposta do neon de chão (T-211+)

- **Gleditsias adultas d/e/f** (`blender/scripts/build_tree_kit.py`, só essas 3; a/b/c iguais): a copa era rala (28 tufos
  com cartão de 1,35 × o raio do grupo) e, achado novo, o tronco do modelo de perto (LOD0) começava a 4–5 m do chão (o
  decimate COLLAPSE com razão ~1% apagava o pé do tronco comprido e liso, deixando agulhas de área zero): a copa
  "voava". Agora 44 tufos de 1,6 × o raio, LOD1 com 9 tufos (era 6) e, quando o tronco reduzido começa acima de 0,3 m, um
  cone de 8 lados do chão até 0,6 m dentro do que sobrou (`_base_trunk`, raio medido no original). Triângulos no .glb:
  LOD0 460–646 (a faixa das 6 era 279–655), LOD1 48 (era 36). Mesmas alturas, mesmos lugares (sem mudar `roadside_trees.gd`).
- **Retrato do duelo**: o busto renderizado do boneco do cenário (T-186) + rosto desenhado por cima (T-199) continuava com
  cara de manequim. Trocado por um DESENHO nosso no mesmo estilo dos guardiões Raijin/Fujin (kit da T-204): motorista de
  3/4 com permanente "punch", hachimaki branco com nó atrás, óculos aviador com reflexo neon, bigode fino, corrente de
  ouro sobre camiseta escura e happi (casaco) com lapelas. Duas camadas como antes: `assets/textures/duel/driver_base.png`
  (cores fixas) e `driver_shirt.png` (cinzas; o jogo multiplica pela cor do caminhão). Gerar:
  `godot --path game -s res://tools_dev/make_duel_art.gd -- --only=driver` (janela). `scripts/ui/duel_bust.gd` saiu (era
  só o desenho por cima do busto antigo); os PNG antigos `people/bust_*.png` ficaram no disco sem uso. Um retrato para
  todos os pilotos (rivais mulheres também usam o homem, como antes): retrato por arquétipo/voz fica como ideia, não feito.
- **T-211+ (próximo lote da oficina)**: a ordem da seção 16.2 do catálogo está toda feita (etapas 3–6 = T-231…T-234, lacunas
  = T-234; a etapa 7 é cor L/R/rede/APK/medida = T-211 + T-289). O item aprovado que ficou de fora é da auditoria T-272
  (etapa 6, imagem 3 do Marco): **neon de chão comprável entre as rodas, sem passar sobre o pneu** (a peça de hoje
  `underglow_neon_dx` está marcada AJUSTAR). Feito SÓ até a folha de contato, nada no jogo/loja: 4 modelos (neon contínuo =
  o de hoje refeito, tracejado, 2 linhas, trilho de LED cromado), montados nos trechos livres medidos da saia
  (`side_skirts_r/l.runs`) e cortados também pelas rodas reais (tanque/caçamba tinham um trecho só que passava atrás dos
  pneus), 20 cm para dentro da face da saia e 12 cm acima do fundo dela, mancha de luz no asfalto (shader do neon de chão
  antigo). Ferramenta `tools_dev/proposal_underglow_t288.gd`, prints `bash tools/capture_t288.sh [neon|folhas]`.
  **Precisa do Marco**: aprovar (ou não) os 4 modelos antes de virarem peças.

## 2026-11-04 · T-289 · V8: APK de teste (protocolo 29) e medidor de desempenho para o celular

- **APK gerado a pedido explícito do Marco** ("item 5"), pelo procedimento da T-270 agora num script:
  `bash tools/export_apk_clean.sh [PASTA_DA_COPIA] [SUFIXO_DO_ANTERIOR]` (`git archive` do commit + cache `game/.godot`,
  Min/Target SDK vazios só na cópia, confere ponteiros do LFS, assinatura e SHA-256; o APK anterior fica como
  `builds/kaido-bakuso-debug_<sufixo>.apk`).
- **Medidor de desempenho** (`game/scripts/debug/perf_probe.gd`, `PerfProbe`): só existe na build de DEBUG (o APK de teste)
  ou com `--perf`; Opções > Avançado > "Medidor de desempenho (teste)" (desligado por padrão, `[advanced] perf_probe`).
  Na corrida mostra uma linha embaixo do retrovisor (FPS, ms do quadro, pior quadro, RAM, vídeo, rota, modo, fase) e grava
  cada quadro por fase (abertura / corrida / fim; os 2 s iniciais de cada fase ficam de fora). Ao sair da corrida grava
  `user://perf/perf_<data>_<rota>_<modo>.txt` + uma linha em `user://perf/resumo.txt`, imprime `PERF_T289 ...` (logcat) e
  COPIA o relatório (o Marco cola numa mensagem); app indo para o fundo = `perf_parcial.txt`. Botão "Copiar relatórios
  de desempenho" junta o resumo e os 3 últimos. Números: FPS médio, FPS do pior segundo, 1% e 0,1% pior (FPS médio dos
  quadros mais lentos), tempo de quadro médio/mediana/95%/99%/pior, quadros > 33 ms e > 50 ms, RAM/vídeo/texturas
  (média e pico), chamadas de desenho e triângulos; cabeçalho com aparelho, Android, CPU, GPU, tela, rota, hora, modo e
  opções. Só lê o motor (nada de simulação, rede, física ou preços).
- **Roteiro**: `docs/MEDICAO_CELULAR.md` (instalar com adb, 6 corridas: 3 rotas na Média + viaduto Baixa/Alta + montanha
  com vida do cenário, como mandar o resultado). Nenhum celular estava ligado no adb: **nenhum número de celular foi
  medido**. Exemplo do formato medido no PC em `docs/capturas_t289/exemplo_relatorio_PC_nao_celular.txt`.
- **Precisa do Marco**: não existe meta de FPS para o celular escrita nos docs; ele decide com os números (referência
  comum: 30 FPS estáveis).

## 2026-11-04 · Respostas do Marco: T-288, T-289 e conferência
- **Aprovado** ("aprovo tudo"): retrato novo do duelo, árvores (Gleditsias d/e/f) e os preços/pesos propostos das etapas 4a e 4b do T-272 (lista em `docs/CONFERENCIA_MARCO.md`; deixam de ser proposta).
- **Neon de chão**: os 4 modelos (contínuo, tracejado, duas linhas, trilho de LED cromado) viram peças da loja e ACRESCENTAM; NÃO substituem a peça de hoje (`underglow_neon_dx` fica).
- **Vozes**: o Marco não disse que ouviu a reigi_f32 e a aniki_m40; as 42 falas restantes (gasto de créditos) só depois de aprovação explícita das vozes.

## 2026-11-04 · Vozes aprovadas pelo Marco (T-293)
- `reigi_f32` (calma, educada) e `aniki_m40` (caminhoneiro gritando) APROVADAS depois de ouvir as amostras: gerar as 42 falas restantes (21 de cada), 2 tomadas, ~2.000–2.600 créditos.
- As 6 vozes novas por estilo (T-292) devem soar DIFERENTES das já existentes e próximas do tom pedido (confirmado pelo Marco).

## 2026-11-04 · T-291 · Neon de chão entre as rodas: 4 peças NOVAS da loja (aprovação do Marco; a peça de hoje fica)

- **Peças** (lugar LATERAL > Neon de chão, o mesmo da `underglow_neon_dx`, que continua igual e à venda; como é o mesmo
  lugar, fica UM neon de chão instalado por vez e o outro volta para a garagem): `underglow_tube` "Neon de chão contínuo"
  (canal + tubo; cor de fábrica Cromo + ciano), `underglow_dash` "Neon de chão tracejado" (traços de ~0,28 m numa base
  estreita; Preto + rosa), `underglow_twin` "Neon de chão de 2 linhas" (2 tubos, o de baixo mais fino; Preto + verde) e
  `underglow_led` "Trilho de LED cromado" (trilho cromado com LEDs virados para fora; LED âmbar). Desenho e medidas da
  proposta da T-288 (`docs/capturas_t288/folha_neon_modelos.png`).
- **Encaixe medido em cada caminhão** (`game/scripts/truck/underglow_fit.gd`, `UnderglowFit`, fit `underglow`), sem
  Blender e sem regerar encaixes: usa os trechos livres medidos do baixo da lateral (`side_skirts_r/l.runs`: tanque,
  bateria, degraus e postes da lona já ficam de fora), 20 cm para dentro da face da saia e 12 cm acima do fundo dela;
  corta pelo PNEU de cada roda daquele lado na altura da peça (zona `wheel_*`: pneu + 3 cm, mais 4 cm: no mínimo 7 cm do
  pneu, por isso entra um trecho curto entre as rodas do tandem, como na proposta); o topo fica sempre 5 cm abaixo do
  centro da roda (para-lamas de fábrica e comprados ficam acima do eixo: no Canter a linha desce para 0,29 m); e corta pelo
  que está NA LINHA do neon por dentro da lataria (caixa de bateria na frente do tanque, suportes, para-barro/para-lama de
  fábrica do Canter, tanque do Canter à esquerda), medido por triângulos na malha real (`UnderglowCheck.measure`) e
  gravado numa tabela (`game/assets/vehicles/dekotora/truck/underglow_fit.json`, `tools_dev/measure_underglow_t291.gd`;
  jogo e servidor só leem a tabela). Consequência: o Canter fica com pouco neon no lado esquerdo (1 trecho de ~1 m atrás
  da roda: o tanque ocupa o resto). Mancha de luz no asfalto para fora (mesmo shader do neon de chão antigo,
  `AccessoryGlow`).
- **Cor e padrão** como as outras luzes da oficina (`style: deco`): cor L/R pinta o canal (o trilho de LED é sempre
  cromo) e a cor da luz (neon ou LED) é separada; o chão acende na cor da luz escolhida (também com LED de lente:
  `AccessoryGlow._lamp_color` agora usa `LightPatterns.is_animated`) e segue o padrão de pisca, o freio e dia/noite.
  Quebrada: luzes apagam e o chão deixa de acender; amassada não gira (meta `no_tilt` no `TruckNode.set_part_state`).
- **Regras** (`PartRules`, cliente e servidor): cabe em todo caminhão com trecho livre (os 55 jogáveis e a carreta);
  sem trecho = `reason.unfit`. **Rede**: formato igual (peça comum no descritor; cor da luz no estilo `neon`/`led` que já
  existe), protocolo NÃO muda por causa desta tarefa. **Bots**: NÃO mudaram (o sorteio dos bots é feito em cada cliente
  pela semente: mudar exigiria subir o protocolo e um APK novo). **Rivais** (só no modo offline): Trovão Rosa com o
  contínuo, o da montanha com o trilho de LED, o urbano com o tracejado e o chefe de Kanto com o de 2 linhas.
- **PROPOSTA de preço e peso** (faixa da `underglow_neon_dx`: 24.000 ¥, 18 kg, Destaque 20; regra de Fama pelo preço:
  < 30 mil = 20; raridade Incomum), para o Marco aprovar (lista em `docs/CONFERENCIA_MARCO.md`):
  contínuo 22.000 ¥ / 16 kg / durab. 25 / Destaque 18; tracejado 20.000 ¥ / 14 kg / 25 / 16; 2 linhas 26.000 ¥ / 20 kg /
  25 / 22; trilho de LED 28.000 ¥ / 24 kg / 35 / 22. Ficam em `BALANCEAMENTO.md` só depois da aprovação.
- Conferência: `tests/test_underglow_t291.gd` (55 combinações × 4 modelos × 2 lados, longe do pneu, abaixo do eixo,
  tabela atual, junto com saias/para-lamas/degraus/escadas/escapamentos/para-choque traseiro em 8 caminhões, cor/padrão/
  dano no caminhão, loja e servidor), `docs/REPORT_ENCAIXE.md` (seção do neon de chão), sonda
  `tools_dev/probe_underglow_t291.gd`, prints `bash tools/capture_t291.sh` → `docs/capturas_t291/`.

## 2026-11-04 · T-292: 6 vozes novas de tom dramático (só amostras)
- **Pedido do Marco**: vozes com o ESTILO/tonalidade de anime de ação que ele citou, mas **originais**: nada de imitar
  voz de dublador, pessoa real ou personagem; **nenhum nome** de personagem, ator ou obra nos prompts do ElevenLabs,
  nos ids, nos nomes em pt-BR nem nos docs do jogo. Todas descritas só por tom e arquétipo, todas em japonês.
- **As 6 vozes (leva 3)**, id neutro + nome na garagem (`voice.name.<id>` no i18n; as antigas continuam com o nome do
  arquétipo) + perfil de 24 falas de um dos 5 arquétipos (mesmos ids de fala, texto próprio em `VoiceDef.overrides`):
  - `boss_m50` "Sombrio, 50 anos": vilão grave, imponente, lento, arrogante (perfil educado, mas fala SEM keigo:
    ore/kisama, -n); prévia 3 (98 Hz) porque a de melhor nota (2) tinha o timbre colado no oyaji_m60; speed 0.92.
  - `leader_m35` "Líder frio, 35 anos": calmo, frio, monótono, frases curtas (perfil veterano); prévia 1, a mais
    plana (103 Hz, 4,3 semitons); stability 1.0 (Robust).
  - `rookie_m18` "Novato teimoso, 18 anos": jovem, enérgico, gritado, determinado (perfil yankii, menos vulgar);
    **2º Voice Design**: o 1º saiu agudo demais (270–350 Hz, voz de menino; prompt pedia "tenor", prévia só de gritos);
    o 2º pede "clearly male, mid-range, not a boy" com prévia de frases normais + exclamações → prévia 3, 156 Hz.
  - `cool_f30` "Serena e fria, 30 anos": calma, séria, fria (perfil veterano); prévia 1 (185 Hz, a mais plana e a
    mais distante da reigi_f32; a 2 era quase igual a ela); stability 1.0.
  - `fierce_f20` "Brava e decidida, 20 anos": forte, expressiva, brava (perfil durona); prévia 3 (316 Hz, a mais
    expressiva; a 2 era colada na anego_f30).
  - `gentle_f18` "Tímida e gentil, 18 anos": suave, tímida, voz baixa, keigo simples com hesitação (perfil educado);
    **2º Voice Design**: o 1º saiu infantil (420–450 Hz) → prompt "natural medium pitch, not childish/squeaky" →
    prévia 2, 308 Hz; speed 0.95.
- **Escolha da prévia**: o Voice Design agora tem 2 passos (`--design VOZ --previews-only` gera e analisa;
  `--adopt VOZ --pick N` cria a voz sem novo gasto); a nota soma altura (F0 alvo por voz), aspereza e, nas vozes
  frias/enérgicas, a melodia (IQR do F0 em semitons, `SPREAD_PREF`). `tools/voice_compare.py` compara timbre (MFCC),
  altura e melodia com as vozes que já existem (sem créditos): as escolhidas ficaram longe das antigas.
- **Tom de cada fala** (marcação do v3) por voz em `VOICE_TAGS` (`tools_dev/gen_voice_docs_t276.gd`), já no texto do
  CSV (ex.: tímida `[timidly]`, líder `[coldly]`/`[calmly]`, vilão `[arrogantly]`/`[menacingly]`).
- **Rede**: protocolo **30** — o sorteio da voz dos bots pela semente (servidor e cliente) passa a ter 17 vozes; as
  6 novas entram no sorteio dos bots e na lista da garagem. APK novo só quando o Marco pedir.
- **Amostras** (3 por voz, 2 tomadas, escolhidas pela duração; transcrição Scribe igual ao texto nas 18): boss 01/16/19,
  leader 02/19/30, rookie 01/14/30, cool 02/19/30, fierce 01/26/29, gentle 10/27/30. As falas lentas/hesitantes passam
  de 2,5 s (vilão 19 e 16 ~3,5 s; tímida 27 3,6 s e 30 3,4 s): o diretor usa a duração real, sem sobrepor.
- **Precisa do Marco**: ouvir as 18 amostras e aprovar cada voz (ou pedir ajuste); só com a aprovação gerar as outras
  21 falas de cada (126 falas; nesta tarefa cada tomada custou ~10 créditos, então ~2.500–3.500 créditos com 2 tomadas e as regeradas).

## 2026-11-04 · T-293: reigi_f32 e aniki_m40 completas
- As 42 falas que faltavam (21 de cada) geradas com 2 tomadas; a tomada fica pela duração, exceto quando a
  transcrição (Scribe) mostrou outra palavra: `aniki_m40_15` = tomada 2 (a 1 saiu "しゃおとう" em vez de じょうとう) e
  `aniki_m40_10` 失せろ, lido "shisero" em 4 tomadas (o v3 erra a leitura do kanji 失 na voz rouca) → enviado em
  hiragana `うせろっ！` (`text_overrides`, mesmas palavras), tomada 6 correta. `reigi_f32_10` saiu "冷えて" numa
  leitura e "消えて" na outra: é o reconhecedor, ficou.
- 9 das 48 falas das duas passam de 2,5 s (aniki 16, 17, 23, 26, 28; reigi 19, 26, 27, 28; a mais longa é aniki 16, 3,8 s com risada): ficam, o
  diretor segura o canal pela duração real.

## 2026-11-04 · Feedback do Marco sobre as vozes novas (T-294)
- As 6 vozes novas estão num bom tom, MAS as masculinas parecem a mesma pessoa falando com tom/emoção diferentes. O Marco quer uma VOZ (timbre/personalidade) distinta para cada personagem, não só mudança de tonalidade. Pedido: voz única para cada um (todas as masculinas, e as femininas se ficarem parecidas entre si).
- **Diagnóstico (T-294)**: nova medida de timbre fixa (`tools/voice_compare.py`: MFCC padronizadas pela média/desvio das 380 prévias japonesas da biblioteca do ElevenLabs, por gênero, `tools/voice_timbre_ref.json`; 0 = mesma cor, ~1 = vozes sem relação). Calibração: a mesma pessoa (duas metades da mesma gravação) dá 0,07 (p90 0,21); duas pessoas diferentes dão 1,0 em média (p10 0,53). Nas prévias calmas do Voice Design, as 15 duplas masculinas ficaram TODAS abaixo de 0,80 (de 0,08 líder×novato a 0,65; com as falas do jogo, de 0,12 a 0,57; yankii×aniki 0,14). Femininas: anego×reigi_f32 0,27, anego×cool 0,39, reigi_f32×cool 0,42, anego×fierce 0,50; a tímida já era outra (0,72–1,18). Causa: o Voice Design gera vozes do mesmo "falante médio" mudando o tom.
- **Nova origem das vozes = biblioteca de vozes compartilhadas do ElevenLabs** (`tools/voice_library.py`): vozes de pessoas reais que publicaram a própria voz (uso autorizado, não é imitação); a conta Creator (paga) dá uso comercial do áudio gerado (Terms + Prohibited Use Policy + Voice Library Addendum). Filtro obrigatório: ja-JP, custo 1×, sem moderação ao vivo, aviso de remoção ≥ 365 dias, sem "imitação/impressão" na descrição. Nomes e descrições da biblioteca NÃO entram no jogo nem nos docs (só voice_id, id do dono e etiquetas; licença por voz em `docs/AUDIO_FONTES.md` e no json `candidates`). Modelo de fala dessas vozes: **eleven_v4** (verificado para elas, mesmas marcações, mesmo custo); as vozes atuais seguem no v3.
- **Escolha**: busca exaustiva em listas curtas por personagem (etiquetas + descrição + altura) maximizando a menor distância entre as novas; 10 candidatas: 7 masculinas (yankii_m35, oyaji_m60, reigi_m30 — que não tinha voz —, aniki_m40, boss_m50, leader_m35, rookie_m18) e 3 femininas (anego_f30, cool_f30, gentle_f18); reigi_f32 (aprovada) e fierce_f20 ficam. Distância entre falantes (prévia longa e calma, mesma condição do diagnóstico): masculinas 20 de 21 pares ≥ 0,80 (menor 0,82; exceção yankii×líder 0,62, que no jogo falam de jeitos opostos: nas amostras dão 0,91); femininas 10 de 10 ≥ 0,83 (prévia + amostras, com reigi_f32 e fierce_f20). Nas 3 falas curtas a medida varia muito com o jeito de falar (a mesma pessoa dá 0,1–0,7 entre prévia e falas), então ela não decide sozinha: o Marco decide pelo ouvido. O 1º yankii da biblioteca (jovem agitado) ficou colado no novato e no aniki nas falas gritadas e foi trocado por um grave e rouco; o 1º aniki gritando subiu para 190 Hz (perto do novato) e foi refeito com voz grossa (`[gruffly]`).
- **Personalidade além do timbre** (`tools/voice_personas_t294.py`): cada candidata tem jeito de falar próprio nas amostras — yankii de Kanto arrastando vogais ("gorā"), veterano com fala de velho ("washi", "-wai"), educado em keigo de locutor, aniki em kansai-ben ("dokan kai", "ōkini"), vilão arrogante, líder seco, novato calouro ("-ssu", "senpai"), durona de irmã mais velha, serena contida, tímida hesitante — com velocidade, estabilidade e marcação v4 por personagem. Esse texto só vira o texto do jogo (`gen_voice_data_t276.py`) se o Marco aprovar a troca.
- **Nada no jogo muda antes da aprovação**: amostras em `game/assets/audio/voices_v2/<voz>/` (ids provisórios no json `candidates`, raws em `audio_src/voices/<voz>_v2/`), tocadas só pela cena `voice_test.tscn` (botão NOVA ao lado de cada fala, `VoiceCandidates`); VoiceBank, protocolo (30), sorteio dos bots e arquivos em `voices/` intocados. Protocolo não muda.
- Pendente com o Marco (ver `docs/CONFERENCIA_MARCO.md`): trocar/manter/outra pessoa para cada um dos 10; com a troca, escrever as 21 falas restantes no jeito novo e gerar (~1.000–1.150 créditos por personagem, ~10–11,5 mil os 10).

## 2026-11-04 · Vozes aprovadas (T-295)
- O Marco ouviu as 10 candidatas da T-294 e APROVOU TODAS ("adorei, muito bom, todas aprovado"): trocar as 10 vozes de hoje pelas pessoas novas (7 masculinas, 3 femininas; reigi_f32 e fierce_f20 ficam). Com isso ficam aprovados também: vozes de falantes reais licenciados na biblioteca (não é imitação), sotaques/gírias das personas (aniki em kansai-ben etc.) e yankii_m35 = a versão grave e rouca. Gerar as 21 falas restantes de cada uma no jeito novo (custo estimado 10.000–11.500 créditos de ~59.700 livres).

## 2026-11-04 · Neon de chão aprovado (T-291/T-296)
- O Marco APROVOU os preços e pesos dos 4 neons de chão (contínuo ¥22.000/16 kg, tracejado ¥20.000/14 kg, 2 linhas ¥26.000/20 kg, trilho de LED ¥28.000/24 kg; Fama 20, raridade Incomum). Deixam de ser proposta.
- **Troca feita (T-295)**: as 10 vozes são as pessoas da biblioteca (json `voices`, modelo eleven_v4 por voz; entradas antigas em `_antigas_t295`, arquivos antigos e brutos em `audio_src/voices/_antigas_t295/`, fora do Git, nada apagado). Texto próprio nas 24 falas de yankii_m35 (`YANKII`), oyaji_m60 (`OYAJI`), aniki_m40 (`ANIKI`, kansai-ben) e anego_f30 (`ANEGO`) e o novato com "-ssu" em todas (`ROOKIE`); vilão 17 com "ふっ…"; boss/leader/cool/gentle/reigi_m30 mantêm o texto que já tinham (era o das amostras). Marcação por voz em `VOICE_TAGS` e por fala em `LINE_TAGS` (`gen_voice_docs_t276.gd`). As 30 amostras aprovadas viraram as falas 01/17/30 (texto idêntico, sem regerar). `VoiceDef.design_prompt` = "Voice Library (T-295): voz <id>..." (a doc mostra a origem em vez do prompt).
- 210 falas novas, 2 tomadas, conferidas pela transcrição (`tools/voice_verify_t295.py`): todas dizem o texto; trocas: `oyaji_m60_12` tomada 2 ("nō"); `yankii_m35_28` e `aniki_m40_28` com みち em hiragana (`text_overrides`: o v4 lia 道空け… como "doa/mitsu"); `cool_f30_04` transcrito 透は = mesma pronúncia (ficou). As 12 falas acima de ~3,6 s (até 4,46 s) foram refeitas com `[quickly]` (agora ≤ 3,54 s). Alvo de duração limitado a 2,5 s nos dados (a real fica em `audio_durations`).
- Ids, perfis, sorteio dos bots e rivais não mudam (o sorteio usa os ids, não o áudio): **protocolo continua 30**. Garagem: nomes iguais (o texto e a voz trocam pelo id). As vozes antigas de Voice Design continuam na conta do ElevenLabs (não apaguei).

## 2026-11-04 · Som do motor: preferências do Marco (T-298)
- Sons que o Marco mais gostou: `antes_elevenlabs`, `demo_i6t_syn`, `demo_i4_syn`, `depois_6cil_estalos`, `depois_6cil_cabine`, `antes_6cil_prep_reto`, `antes_6cil_padrao`, `depois_v8_chamines_jake`. Objetivo: aproximar o motor do jogo do que ele gostou (analisar o que esses sons têm em comum e ajustar padrão/perfis).
- Arquivos achados (todos existem com o nome dado): `docs/audio_t220/antes_elevenlabs.wav`, `docs/audio_t260/demo_i6t_syn.wav`, `docs/audio_t260/demo_i4_syn.wav`, `docs/audio_t197/{depois_6cil_estalos,depois_6cil_cabine,antes_6cil_prep_reto,antes_6cil_padrao,depois_v8_chamines_jake}.wav`. Favoritos = 3 do ElevenLabs + 5 dos loops sintetizados da T-197. **Nenhum** da gravação real (T-260, 0 de 3) nem do sintetizador novo (T-220, 0 de 3).
- Análise (`tools/audio_t298_analyze.py` → `docs/audio_t298/analise.txt`, 8 favoritos × 12 não escolhidos das mesmas pastas): em comum, pouco zumbido em 62–125 Hz acelerando (−10,7 × −5,9 dB, a maior diferença), mais 125–500 Hz e 500 Hz–4 kHz (brilho 783 × 674 Hz), mais variação no tempo, lenta mais perto da aceleração (6,5 × 8,2 dB). Não escolhidos: gravação real com grave numa faixa só e buraco em 125–500 Hz; sintetizador novo com lenta 12 dB abaixo e escuro; 6 cil. sintetizado puro dominado pelo zumbido (escuro, 359 Hz); preparado com escape reto no jogo (camada aberta a −1 dB: fino e áspero); Canter no jogo 3 dB mais baixo (some na estrada); assobio da turbina simples (1,45 kHz) 7 dB acima do motor.
- **Padrão do jogo = `loops`** (sintetizados, T-197) no PC e no celular (`engine_audio.tres`); `rec`, `synth`, `mix` continuam em Opções > Áudio > Som do motor e na cena de teste, e entrou **"Antigo (ElevenLabs)"** (`old`; antes só com `--engine-sound=old`), que vale para o caminhão do jogador (`EngineSounds.player_legacy()`); rivais ficam nos loops. CPU: no padrão o sintetizador fica desligado (igual ao `rec`).
- Ajustes: voz `i6` refeita em `tools/synth_truck_audio.py` (lp 1900→2500, ronco 105→122 Hz +2 dB, médio 520→610 Hz +8,5 dB, cano 7,5→6,8 ms, aspereza 2,0→2,5, batida 0,55→0,65, irregularidade 0,10→0,11): 62–125 Hz −2,2 dB, 500 Hz–1 kHz +3,6 dB, brilho 359→469 Hz. `i6t`, `v8` e `i4` iguais (o Marco gostou deles). Escapamento padrão com ronco aberto a −10 dB só no caminhão do jogador (`open_near_only`); escape reto −1→−4 dB; turbina simples −3 dB sobre os loops (`SYN_TURBO_DB`, dupla igual); Canter +2 dB (`SYN_VOICE_DB`). Nada muda na simulação nem na rede (protocolo igual).
- **Decisão pendente do Marco**: ficar com os loops ajustados (padrão de hoje) ou pôr o ElevenLabs como padrão do 6 cil. (padrão e preparado; V8 e Canter continuam nos loops). Ouvir `docs/audio_t298/` (README).

## 2026-11-05 · T-299 · Imagens do Marco em docs/Murais/Pinturas: murais, traseiras e tetos (grupo Pinturas)

- **17 imagens** (Animal 3, Demon 4, Dragon 4, Mascara 6; a 7ª da Mascara, "Galeria ... Kitsune1.png", é cópia idêntica
  da "Galeria" e foi ignorada) viraram **31 peças**: 9 murais (um desenho por lado), 20 pinturas da traseira (uma por
  imagem + a galeria inteira + os 3 painéis que só existem na galeria) e 2 tetos (dragões). Arte do Marco gerada por IA
  por ele (uso por decisão dele; créditos em `docs/CREDITOS_MURAIS.md`, sem afirmar domínio público). Grupo **Pinturas**
  (a pasta do Marco chama "Pinturas"; trocar para Wallpapers = um campo `group`).
- **Escolha do Claude: uma textura por imagem, várias peças por recorte.** `PaintFit.tex_uv` (opcionais por arte no
  catálogo): `crop` (pedaço da textura), `flip` (espelho na horizontal, só imagem SEM texto/kanji; o gerador recusa as
  outras) e `rot` (teto: recorte girado 90°). A mesma imagem no mural, na traseira e no teto não pesa nada a mais no APK.
  Sem os campos = textura inteira (todas as pinturas antigas iguais).
- **Variantes por proporção, de graça** (mesma textura): mural 3:1 (baús e caçamba, `keep` 0,45 seguindo o rosto) e
  faixa 20:1 (tampas da graneleira/Lona verde: antes esticavam até 3x); traseira 1,17:1 (portas), 2,2:1 (caçamba) e 5:1
  (tampa de trás); teto 1:3. Cada face pega a mais perto e estica no máximo 7%.
- **Lados**: rosto/cabeça à direita no lado direito; no esquerdo vai outra imagem com o rosto à esquerda ou (sem texto) a
  mesma espelhada (pantera negra, tigre branco, dragão vermelho dos templos). O oni com 鬼/鬼神 nunca é espelhado: os
  pares são oni com o rosto mais à direita (dir.) × mais à esquerda (esq.). Máscaras ficam de frente (qualquer lado).
- **Galeria de máscaras** (6 painéis 3 x 2): rearrumada em 2 colunas x 3 linhas (1,34:1, quase a porta; a fresta das
  portas cai entre as colunas). Os painéis neon/hannya/azul repetem imagens que já vêm sozinhas com mais resolução, por
  isso só os 3 novos (oni vermelho e dourado, oni negro e dourado, kitsune) viraram traseira própria. **PRECISA DECISÃO**
  (opções no LOG): manter assim, galeria também como mural, ou cada painel como peça.
- Preços = PROPOSTA (faixa da T-266): mural 30.000 ¥ / Destaque +22, traseira 14.000 ¥ / +12, teto 12.000 ¥ / +10
  (incomum, sem trava de fama).
- **Peso**: ETC2 14,0 MB (17 texturas até 1536 x 1024, cor em JPG q92 no Git = 12,1 MB; em PNG seriam 42 MB). Teste
  `test_paint_t299` segura < 15 MB. Reduzir (ex.: imagens 16:9 e 3:2 para 1280 px) baixaria para ~10 MB com murais menos
  nítidos de perto.
- **Reexecutável**: `python -I tools/import_murais_t299.py [--scan]` varre `docs/Murais` (md5: cópia repetida é ignorada;
  Paria = T-266 e as soltas anime = T-242 são só relatadas), regera só a textura nova/mudada (`paint_t299/fontes.json`) e
  escreve catálogo/.tres/nome de todas as peças da tabela (idempotente).
- **Soltas de docs/Murais** (`laterado D.jpeg`, `lateral*.png/jpeg`): são os 5 murais anime da T-242, ainda em proposta
  e **fora do jogo** (nenhuma duplicação). Colocar no jogo depende do OK do Marco na folha `docs/capturas_t242/anime_proposta.png`.
- Bots/rivais **não** usam as peças novas (listas fixas em `TruckConfig`): **protocolo não muda** (30). Para ver no
  celular é preciso um APK novo (só quando o Marco pedir).

## 2026-11-05 · Personagem Rival1 e murais (T-301)
- Murais da T-299: o Marco testou e achou as pinturas "muito boas" (galeria, grupo, anime solto e preços ainda sem resposta explícita).
- **Rival1 (modelo Meshy em docs/Referencias/chefe_01/Rival1): licença conferida pelo Marco, PODE USAR.** Onde: (1) foto/retrato dele nas telas de Fretes e de Campanha; (2) quando um caminhão for apresentado (abertura/apresentação do rival), o modelo 3D aparece ao lado do caminhão.
- **Feito (T-301, especialista) — A CONFERIR PELO MARCO.** Modelo levado ao jogo por `blender/scripts/build_t301_rival1.py` (10,4 mil triângulos, 66 ossos, textura 4096 → 1024 e rugosidade 512, ETC2 0,87 MB; `assets/people/rival1/rival1.glb`), cena `RivalFigure` (`scenes/people/rival_figure.tscn`) com a animação do Mixamo (braços cruzados, respirando) em loop e luz própria (contra-luz ciano + luz quente) para ler no estúdio preto. Retrato 512x640 renderizado do mesmo 3D (`assets/ui/portraits/rival1.png`). **Quem usa**: campo novo `RivalDef.figure`; só o **chefe** (`boss_kanto`, Imperador da Estrada) usa o Rival1; os outros rivais continuam com o piloto desenhado da T-288 (A CONFIRMAR). **Onde**: (1) CAMPANHA virou uma tela (antes ia direto à corrida): próximo trecho, a "foto" do rival dele numa placa laqueada com moldura dourada (estilo do menu T-300), o recorde, a provocação e CORRER (se o rival recusar, mostra a fala e o botão abre FRETES; com tudo vencido, mostra o chefe); (2) FRETES: placa pequena com o rosto do chefe no rodapé ("aceita o desafio" / "ainda recusa"); (3) apresentação = a abertura do duelo: o Rival1 em pé ao lado do caminhão do chefe, por fora, desde a entrada até a arrancada, e a foto dele na faixa do piloto. Qualidade Baixa: sem o 3D (só a foto na faixa). Não há outra apresentação de caminhão de rival no jogo (a garagem não apresenta rivais). Online: nada muda (os rivais online são pessoas/bots; protocolo continua 30).


## 2026-11-05 · Marco aceita as recomendações (T-299, T-300, T-302)
- **T-299**: galeria de máscaras = (a) como está (1 traseira com as 6 + 3 traseiras das máscaras só da galeria); grupo = Pinturas; preços APROVADOS: mural ¥30.000/+22, traseira ¥14.000/+12, teto ¥12.000/+10 (31 peças). Murais anime soltos da T-242: NÃO entram agora (dependem de o Marco aprovar `docs/capturas_t242/anime_proposta.png`).
- **T-300**: toque no celular = 1 toque entra (como está). Rival1: substituído pela T-301 (o Marco liberou o uso: fotinha em Fretes/Campanha e 3D ao lado do caminhão na apresentação).

## 2026-11-05 · Murais anime da T-242 aprovados (T-303)
- O Marco mandou colocar no jogo os 5 murais anime soltos de `docs/Murais` (`laterado D.jpeg`, `lateral 2.png`, `lateral 3.png`, `lateral 4.jpeg`, `lateral esquerdo 2.jpeg`, `lateral esquerdo.jpeg`, `lateral.png`; ver `docs/capturas_t242/anime_proposta.png`), no grupo Wallpapers (+~4 MB). Aprovação dada ao ver a proposta.

## 2026-11-05 · Respostas do Marco sobre o Rival1 (T-301/T-304)
- O modelo Rival1 é só do chefe; o Marco vai fazer outros modelos novos depois para os outros rivais.
- A tela de Campanha antes da corrida FICA (um toque a mais). Pedido novo: na tela de Campanha aparecer o MAPA da estrada (o trecho/rota) e a carinha do chefe.

## 2026-11-05 · T-303 · Murais anime da T-242 no jogo (grupo Wallpapers)

- Os 7 arquivos soltos de `docs/Murais` viraram **12 peças Wallpapers**: 5 murais (os pares da proposta da T-242), 6
  pinturas da traseira (as 6 imagens com resolução que serve na porta) e 1 teto (`laterado D`, cidade neon). Ids
  `wall_anime_*`, `wallrear_anime_*`, `wallroof_anime_neon`. Preços = PROPOSTA (como a T-299): mural 30.000 ¥/+22,
  traseira 14.000 ¥/+12, teto 12.000 ¥/+10.
- Mesma ferramenta da T-299 (a tabela ganhou, opcionais: `box` = só um pedaço vai para a textura, sem a tarja preta;
  `regions` = faixas dentro da imagem, cada uma com o seu rosto; `mural_aspect` = imagens largas (4:1, 6:1) usam a própria
  proporção; `out`/`group`/`task`/`origin` por imagem/peça). As peças da T-299 não mudaram (só ganharam `task: "T-299"`).
- **Escolha do Claude**: rosto olhando para a frente do caminhão, como na T-266/T-299, espelhando as imagens sem texto que
  estavam com o rosto do lado errado (neon esq., quimono dir., lua dir., kitsune dir., cyber dir.). A `lateral 2.png` tem
  um carro com placa: não espelha; por isso no "cyber" ela foi para o lado esquerdo e a faixa 2 da `lateral 3.png` para o
  direito (mesmo par da proposta, lados trocados).
- `lateral 3.png` (faixas de 250 px de altura) não ganhou traseira: ficaria borrada na porta. Peso ETC2 4,31 MB.
- Bots/rivais não usam: protocolo não muda (30). APK novo só quando o Marco pedir.

## 2026-11-05 · Preços da T-303 e dopamina (T-307/T-308)
- Preços dos murais anime (T-303) APROVADOS: mural ¥30.000/+22, traseira ¥14.000/+12, teto ¥12.000/+10 (12 peças).
- `docs/PROPOSTA_DOPAMINA.md`: o Marco mandou fazer TUDO na ordem sugerida, até o final: (1) B1+B2+B4 cerimônia do fim da corrida; (2) A1–A4 combo, rival reagindo, pausa dramática, vibração; (3) C1+C2 álbum de pinturas e revelação de peça; (4) B3 carta do rival, C3 modo foto, D1/D2 frete do dia e sequência de dias (D3 baú grátis, nunca dinheiro real); (5) E1/E2 ranking entre amigos e vitrine no pátio multiplayer. Números de recompensa: proposta do Claude, dentro de `docs/BALANCEAMENTO.md`.

## 2026-11-05 · T-308 etapa 1 · Cerimônia do fim da corrida (B1 + B2 + B4)

- **O que entrou**: a tela de resultado conta o PAGAMENTO e a Fama subindo (moedas tilintando, o tom sobe junto), a placa
  laqueada da NOTA cai com o taiko (letra S / A / B / C, no estilo das placas do menu T-300; sem kanji, T-309) e, se algo melhorou, a
  faixa NOVO RECORDE aparece com brilho e sino (primeira vitória no trecho, tempo melhor, nota melhor, Destaque maior).
  O primeiro toque/tecla/botão do controle PULA a animação (mostra tudo pronto); o seguinte é o CONTINUAR de sempre.
- **Nota não muda dinheiro nem Fama** (é só meta). Números da nota = proposta em `docs/BALANCEAMENTO.md` ("Nota da
  corrida"): S ≥ 90, A ≥ 72, B ≥ 52, C abaixo ou derrota. **Escolha do Claude**: derrota e tempo esgotado = C sempre.
- **Perfil**: chaves novas opcionais `routes_done[trecho].best_grade` e `best_destaque` (perfil antigo funciona sem
  elas; a primeira corrida depois da atualização só preenche, sem faixa falsa). Nada foi migrado nem apagado.
- **Rede**: o servidor já chama `apply_race_result`; a nota e as faixas vão dentro do resultado (`grade`,
  `highlights`). Cliente antigo ignora; servidor antigo não manda (o cliente calcula a nota e fica sem faixa). Protocolo
  não muda por esta etapa.
- **Sons**: sintetizados no PC (sem ElevenLabs, 0 créditos): `tools/synth_t308_audio.py` grava `coin_tick` e
  `record_sparkle` (e os das próximas etapas); taiko, `fame_up` e fanfarra já existiam.
- **Sem escrita japonesa na interface (T-309)**: a nota é a letra, a faixa usa ícones (troféu, relógio, estrela, raio).

## 2026-11-05 · Sem escrita japonesa na interface (T-309)
- O Marco decidiu: o jogo NÃO é japonês, o Japão é só referência. Tirar as letras japonesas (kanji/kana) de menus, telas, HUD, loja, garagem, notas e legendas. O texto da interface fica em português (pt-BR) com tradução em inglês (en). A escrita japonesa fica SÓ nas placas e letreiros dentro do mundo do jogo (cenário, caminhões, estrada, neon do posto etc.).
- Vale também para o que a T-300/T-308 criaram: faixas do menu (全国制覇 etc.), nota S/A/B/C (usar letras, não 極/優/良/可), legenda de fala (pt/en no lugar de pt/romaji/kanji).

- **Selo 爆走 do logo (T-309): MANTIDO** (decisão do Marco, 2026-11-05). É identidade do logo, não texto de interface.
- **Feito (T-309)**, por inventário (grep de kanji/kana em `game/`), cada ocorrência classificada:
  - INTERFACE (saiu): faixas do menu (全国制覇, 運送, 車庫, 対戦, 即走, 環境設定, 運転日誌, 退出) → **ícone dourado** no lugar do kanji
    (bandeira, pacote, chave, pessoas, raio, engrenagem, lista, sair; mesma composição e o "carimbo" ao confirmar);
    cabeçalhos da Campanha e do Diário → ícone; placas do menu 所持金/名声 → ícones moedas/estrela, 登録番号 saiu (fica
    "CÓDIGO"); rádio 無線 → "CB"; HUD: relógios 走行時間/残り時間 → só TEMPO DE PERCURSO / TEMPO RESTANTE (chaves `_jp` apagadas);
    abertura do duelo: título 対決 → arte nova **DUELO** (pt-BR) / **DUEL** (en) (`title_duelo.png`/`title_duel.png`, mesma
    pintura; `title_taiketsu.png` fica no disco, sem uso); brasões das faixas e do retrato do rival → **letra** (jogador G,
    humanos G/A/H/R, rivais S/T/G/K = inicial do caminhão); nomes da loja sem kanji (Andon 一番星 → "Andon Estrela nº 1",
    9 tetos e 9 adesivos de frase → "Teto: Caminho de honra", "Frase: Corrida louca" etc., traseiras 鬼/鬼神 e 夏の海);
    nomes dos caminhões só em romaji (Sakura-maru, Ginga-maru...); legenda das falas → Desligada / Português / English
    (antes pt/romaji/kanji); prévia de voz da garagem sem romaji. Nota S/A/B/C e faixas da T-308 já vieram em letras/ícones.
  - MUNDO (fica): pátio 3D do menu (torre 爆走, ドライブイン, 営業中, 食堂, 運送受付, 整備工場), estrada (pórticos com cidade em
    kanji + romaji, placas azuis, túnel 湯坂隧道/トンネル, pedágio 料金所/ETC/一般, obras 工事中/車線減少/この先, 速度落とせ, 止まれ,
    grafite das muretas, neon das lojas, 号棟 dos prédios, portal ゴール + CHEGADA), caminhões (placa japonesa de
    matrícula, letreiro do andon, adesivos e pinturas com frase, murais), selo neon 爆走 do logo (decisão acima).
  - Ferramentas de desenvolvedor (ficam com japonês para conferir o áudio): tela de teste de vozes (`scenes/tools`), visor de
    acessórios; os dados das falas guardam `ja`/`romaji` (geração do áudio). Os pilotos continuam FALANDO japonês.
- **Inglês (T-309)**: `game/data/i18n/en.json` com TODAS as chaves do pt-BR (traduções de jogo, não literais: Destaque =
  Style, trecho = stage, Fama = Fame); chave sem tradução cai no português (`Tr._load`). Legendas das 24 falas × 13 vozes
  em `game/data/voices/subtitles_en.json` (`VoiceBank.text()` devolve `en`). Nomes dos rivais por i18n
  (`rival.<id>.name`, `RivalDef.shown_name`). Dinheiro em inglês = "¥12,345". Opções > Controles > **Idioma** (Português
  (Brasil) padrão / English): troca na hora e a legenda das falas acompanha (se não estiver desligada). Opção antiga de
  legenda (pt + romaji/kanji) abre como Português; chave nova `voice_subtitles` no `settings.cfg`.
- **Regra para o que vier depois**: toda chave nova vai no pt-BR.json **e** no en.json (o teste `test_i18n_t309` acusa
  chave faltando, `%d/%s` diferente e qualquer kanji/kana na interface). Japonês só em placa/letreiro do mundo.
- **Fonte de pincel do menu** (`YujiSyuku-Menu.ttf`): continua no jogo porque os letreiros do pátio 3D (mundo) usam;
  a interface não usa mais. Não foi recortada de novo (a T-308 mexia nela ao mesmo tempo); dá para tirar os kanji da
  interface do recorte depois (alguns KB).
- Rede/protocolo: não mudam (nomes e legendas são locais de cada aparelho).

## 2026-11-05 · Tela de resultado: roteiro do Marco (T-310 = T-308 etapa 1 ampliada)
- O Marco pediu a reestruturação completa da tela de resultado (cena da corrida ao fundo com o caminhão do jogador e o rival, camada escura translúcida, VITÓRIA dourada / DERROTA vermelha / empate, grupos Desempenho · Financeiro · Condição · Danos · Resumo, selo metálico de nota com a MESMA lógica de cálculo, animações curtas leves para Android, CONTINUAR e garagem preservados, sem textos em japonês, sem alterar economia/progressão/fretes/campanha). Substitui o escopo da etapa 1 da T-308 (B1+B2+B4). 'Kirameki' vira 'Fama' na interface.

## 2026-11-05 · Ícones nas faixas do menu (T-311)
- Nas faixas GRANDES do menu (Campanha, Fretes, Garagem, Multiplayer, Corrida rápida) NÃO colocar ícone na frente do nome. Ícone só nas faixas pequenas: Diário (log), Sair e Configurações.

## 2026-11-05 · T-310 · Tela de resultado nova (roteiro do Marco; substitui a tela da T-308 etapa 1)

- **Feito**: a corrida continua ao fundo com uma câmera própria ("result" em `RaceCinema`: o caminhão do jogador de
  frente 3/4, baixo, à esquerda da tela; desliza da câmera da corrida, segue o caminhão até parar; mesma hora, clima,
  chuva e danos; o rival aparece atrás quando está perto). Camada escura só do lado do painel (gradiente). Painel à
  direita (600 px em 960 de base) na identidade do menu T-300: azul-marinho, borda dourada, faixa de cor no topo
  (dourada na vitória, vermelha na derrota), padrão seigaiha bem discreto (`JpPattern`), rosa neon na faixa de recorde.
- **Cabeçalho**: VITÓRIA (dourado) / DERROTA ou TEMPO ESGOTADO (vermelho) + posição; faixa NOVO RECORDE (ícone);
  selo da NOTA (letra grande, moldura de metal pela nota: S ouro com brilho, A prata, B bronze, C aço). **Não existe
  empate no jogo** (as posições são sempre diferentes): não há tela de empate.
- **Grupos**: A Desempenho, B Financeiro (PAGAMENTO RECEBIDO ou SEM PAGAMENTO + o motivo), C Condição (3 barras que
  enchem, verde ≥ 80%, âmbar ≥ 50%, vermelho), D Danos (ícone martelo = amassada, chave = quebrada, estado e barrinha
  de integridade; até 3, o resto "na garagem (aba REPARO)"), E Resumo (etiquetas curtas). "Fama (Kirameki)" virou "Fama".
- **Animação** (≈ 2,5–3 s, pula com toque/tecla/botão): painel entra pela direita, título com impacto, selo da nota
  com escala e taiko, números em sequência com o dinheiro e a Fama contando, barras enchendo, danos piscando um a um
  (estalo), faixa de recorde com brilho, brilho sutil no CONTINUAR.
- **Sem mudança de regra**: todos os números vêm do resultado (`RaceRules.build_result` + `grade`/`highlights` do
  `GameState`); a nota é a mesma `RaceGrade.of`; CONTINUAR é o único botão (a tela antiga não tinha atalho para a
  garagem, então não criei: a navegação não mudou). Perda de carga zero aparece "0 ¥" (antes "-0 ¥").
- **Escolha do Claude**: no demo `--demo=result` a câmera de largada não corta mais a câmera do resultado.

## 2026-11-05 · T-312 · Testes da T-308 etapa 2, rival reage e textos inteiros no resultado

- **Testes errados (não o código)**: o teste do observador do combo largava o bot ao lado, na mesma altura; o bot encosta
  3 vezes no jogador (que vai reto) e o empurra para o acostamento, e cada toque zera a corrente (regra certa). Agora o bot
  larga 40 m à frente e o teste também confere "corrida limpa". A pausa dramática dá 0,47 s de corrida em 1 s real (congela
  0,2 s, lenta 0,35 s a 0,3, volta suave 0,2 s); o teste pedia 0,5–0,8 e esquecia que a volta também é lenta: agora compara
  com a conta da própria linha do tempo. **Números da pausa não mudaram.**
- **Rival reage (A2), escolha do Claude, com falas que já existem (0 créditos)**: `retake` = o rival passa de volta quem o
  passou (até 30 s) → 17 "Foi mal, vou na frente", 12 "Você é lento!", 19 "A estrada é minha!" (chance 0,8);
  `rival_close_pass` = o jogador passa rente perto do rival (até 60 m) → 08, 22, 15 (0,45); `rival_scrape` = o jogador raspa
  → 16 "Haha, bem feito!", 21 "Já acabou?" (0,5; só falas fortes: com "Falas fortes" desligado o rival fica quieto);
  `rival_combo` = combo x10, x20... → 15, 28, 22 (0,7). `retake` e `rival_scrape` já valem na corrida e online (o servidor
  decide as falas; o formato do evento não muda, protocolo igual); os de combo esperam o combo ser ligado à corrida.
- **Resultado**: o 2º destaque (ex.: DESTAQUE NOVO) ganhou uma linha própria na faixa de recorde (a placa fica 12 unidades
  mais alta só nesse caso); nome de peça comprido em DANOS diminui até 11 px e, se ainda não couber, usa 2 linhas;
  "+N na garagem (aba REPARO)" foi para a linha do título DANOS (à direita) para o painel caber em 540 de altura no pior caso.
- **Correção**: pinturas/murais (durabilidade 0) apareciam como "amassada" em DANOS em toda corrida e tiravam pontos da nota
  (`DamageModel.part_state` dividia 0 por 0,001). Agora são sempre "ok", como o dano já fazia (`apply_impact` as pula).

## 2026-11-05 · T-313 · Campanha por capítulos, diálogo com retrato, chefe Ryū e mapa de dados públicos

- **Pedido do Marco**: mapa "Escolha a rodovia" do Japão em relevo; capítulos por região com etapas e um CHEFE no fim;
  diálogo com retrato (3 expressões) antes e depois de cada etapa; primeiro chefe "Ryū, o Homem de Naniwa" com caminhão
  próprio, IA agressiva e intro especial; Campanha = história e chefes, Fretes = carreira de entregas; peça exclusiva.
- **Reuso (não duplicado)**: a tela `CampaignBriefing` (T-301/T-304) e o `RoadMap` foram ESTENDIDOS (mesmos arquivos);
  o duelo (DuelIntro/DuelBand/DuelCards), o `RivalFigure` (Rival1), as vozes e as falas existentes, a `RaceSim` e as
  rotas são os mesmos. Só entraram arquivos novos onde não havia nada (dados da campanha, caixa de diálogo, ajuste do chefe).
- **Escolhas do Claude (a conferir)**:
  - O chefe `boss_kanto` (antes "Imperador da Estrada") **virou o Ryū** (mesmo id: perfis e testes seguem valendo). O
    Rival1 da pasta `docs/Referencias/chefe_01` já tem jaqueta preta com estampa vermelha, cabelo preto arrepiado e
    colar de placa: é o Ryū. Faltam no modelo a cicatriz e a calça cargo bordada/botas (só dá com um modelo novo do Marco);
    o cigarro aceso foi posto só nos 3 retratos (malha simples nossa presa à cabeça). Voz: `aniki_m40` (a de kansai-ben;
    antes `oyaji_m60`). Caminhão: baú preto, peças grandes já existentes em preto/vermelho com LED e neon vermelhos
    (`RivalDef.part_style`), mural e traseira "Dragão de Naniwa" novos (arte nossa, letreiro 浪速/龍/浪速の男 no caminhão =
    mundo, permitido pela T-309). As peças "exageradas" são as maiores da loja (foguete, deque triplo, para-choque torre,
    para-choque traseiro de 2 andares, buzina de navio...), não peças 3D novas.
  - Capítulo 1 = Costa (Trovão Rosa, fim de tarde) → Viaduto (Dragão de Aço, noite) → Montanha (Lua Cromada, dia — a
    rival que não tinha trecho) → **Chefe na Montanha à noite**. Os FRETES não mudaram (a montanha nos fretes continua
    com o chefe como rival).
  - **Campanha separada dos Fretes**: vencer um frete não avança a Campanha. Migração do save: quem tinha vencido um
    trecho na Campanha antiga começa com a etapa correspondente vencida (o trecho 3 contava como o chefe: etapa 3 e chefe
    vencidos e as 2 peças exclusivas entregues; o dinheiro/Fama do prêmio não é pago de novo). Chave opcional
    `profile.campaign` (`CampaignProgress`), `SAVE_VERSION` continua 1, perfil antigo continua válido.
  - Prêmios (dinheiro/Fama por etapa), força do chefe por dificuldade e destaque/valor das peças exclusivas = PROPOSTA em
    `docs/BALANCEAMENTO.md` (T-313). Peça exclusiva proposta = o mural + a traseira "Dragão de Naniwa".
  - Diálogo: falas novas escritas por mim (pt-BR + en), tom yankii para o Ryū ("Vou lutar com um pirralho como você?!");
    cada fala do rival toca uma fala de VOZ que já existe (japonês) parecida no tom (0 créditos). Retrato do Ryū em 3
    expressões renderizadas do Rival1 (cabeça posada + luz: provocando, furioso com luz vermelha, confiante dourado);
    rivais desenhados ganharam 2 rostos novos (sobrancelha/boca). Tela: retrato à esquerda, o jogador à direita.
  - Intro do duelo do chefe: a de sempre (Rival1 3D ao lado do caminhão dele) + faixa vermelha com o selo
    "CHEFE · O Homem de Naniwa"; na qualidade Baixa (sem 3D) o retrato grande do Ryū aparece em pé ao lado da faixa.
  - IA do chefe (só offline, só na etapa da Campanha): copia o motor do jogador com torque a mais, emparelha mais, fecha
    por mais tempo, **corta na frente** depois de passar e usa o Passing para alcançar; Opções > Controles >
    "Dificuldade dos chefes" (Fácil/Normal/Difícil). Bots e rivais normais: nada muda (nem a sequência de sorteio).
  - Mapa: textura nossa a partir de Natural Earth (costa) + SRTM/GMTED2010/ETOPO1 (relevo; Terrain Tiles da AWS), fontes
    em `docs/CREDITOS_MAPA.md`. Duas vistas (Japão de Kyūshū a Tōhoku e Kantō), zoom animado do Japão para o capítulo,
    placas azuis em romaji com cadeado nos capítulos futuros (Tōhoku, Kan-etsu, Chūō, Tōmei, Kansai), estrada atual em
    pontilhado rosa neon andando, cadeados nas etapas fechadas, o caminhão do jogador andando da parada vencida até a
    próxima. Toque no mapa alterna Japão/capítulo. Peso: mapa 0,99 MB + pinturas 1,11 MB + retratos/rostos ~1,3 MB.
  - Menu: as faixas grandes CAMPANHA e FRETES ganharam uma linha de texto ("história e chefes" / "carreira de entregas"),
    sem ícone (T-311).
- **Rede/protocolo**: não mudam (Campanha é offline; o perfil viaja inteiro como antes).

## 2026-11-05 · T-316 · Cigarro aceso do chefe Ryū na boca (3D e retratos)

- **Pedido do Marco**: "ajustar o cigarro do chefe e colocar na boca dele e ele parecer que está aceso e saindo fumaça".
- **Antes**: o cigarro só existia nos 3 retratos da T-313 e ficava enfiado na bochecha (canto da boca errado, apontando
  para o lado da câmera); o modelo 3D não tinha cigarro e a brasa não aparecia.
- **3D (abertura do duelo, Média ou acima)**: cigarro de malhas simples (filtro, papel, cinza, brasa; sem textura) preso
  ao osso da cabeça por `BoneAttachment3D` (acompanha o idle), com a ponta do filtro entre os lábios (medido no modelo:
  lábios em y 0,02 e frente em z ~0,105 no espaço do osso) e o corpo saindo para a frente, para a esquerda dele e um
  pouco caído. Brasa = cor HDR sem sombra (faz glow no estúdio; **sem luz dinâmica**), pulsa devagar com uma tragada a
  cada 4,6 s, e um halo aditivo pequeno. Fumaça = `CPUParticles3D` no mundo (sobe reto mesmo com a cabeça virando),
  18 partículas na Média (22 Alta, 24 Ultra), vida 2,6 s, crescem e somem; só solta fumaça com o cigarro na tela. Na Baixa
  não há figura 3D (a abertura usa o retrato) e o cigarro não teria fumaça.
- **Retratos 2D (Campanha, Fretes, faixa do duelo, diálogo)**: os 4 re-renderizados com o mesmo cigarro (mesma boca, mesmo
  lado), brasa laranja com halo e um fiapo de fumaça. **Escolha do Claude**: nos retratos o cigarro cai um pouco mais que
  no 3D (`DIR_PORTRAIT`), porque a câmera dos retratos fica do lado esquerdo dele e veria o cigarro do jogo de ponta
  (curtinho). Peso: +22 KB nos PNGs; nenhuma textura nova.
- **Limite conhecido**: na abertura do duelo o Ryū ocupa ~170 px de altura; o cigarro vira um pontinho laranja com um fio
  de fumaça (a cena mais perto dele é dos prints `perto_*`, que o jogo não mostra). Se o Marco quiser ver de perto no jogo,
  precisaria de um plano novo de câmera no rosto dele na abertura (mudança de roteiro da abertura: perguntar).
- Rede/protocolo: não mudam (só visual).

## 2026-11-06 · T-324 · Luz dos retratos do chefe Ryū ("estourado, luz na cara, não dá para ver o cigarro")

- **Causa**: a luz principal dos retratos (T-301/T-313) vinha quase do lado da câmera, grande e forte (240–420 W a
  ~2,7 m) + preenchimento de 50–70 W, sobre a pele clara da textura do Meshy em "Standard": medido na caixa do rosto,
  75–82% dos pixels com o vermelho no teto e 3–5% branco puro; o cigarro branco e a brasa (que saía amarelo-branca, a luz
  principal clareava a cor-base dela) sumiam no queixo claro. O tom "confiante" do diálogo (`Color(1.08, 1.0, 0.86)`)
  clareava mais ainda.
- **Feito (Escolha do Claude, mesma pose/expressões/cores)**: retrato "low key" como em fotografia de retrato dramático
  (principal/preenchimento ~4:1, luz curta): principal pequena (0,6 m), alta e do lado de lá do rosto (direita dele),
  70–112 W; preenchimento frio grande e fraco (10–18 W) perto da câmera; contraluz ciano atrás dos dois lados (a do lado
  da câmera fraca, 60 W); luz pontual laranja minúscula (0,06 W) na brasa. Brasa só emissiva (laranja ~255/125/25),
  halo menor, fumaça menos auto-iluminada e indo para o lado. Resultado no rosto: brilho médio 201–215 → 129–141,
  vermelho no teto ~78% → 12–28%, branco < 1%. Tabela em `blender/scripts/lib/t324_portrait_light.py` (`LIGHTS`, por
  expressão); os dois scripts (`build_t313_boss_portraits.py`, agora também com o `rival1.png` normal, e
  `build_t301_rival1.py --only portrait`) usam a mesma.
- **Diálogo**: `DialogueBox.mood_tint` nunca passa de 1 (confiante `Color(1.0, 0.95, 0.84)`, furioso igual ao de antes,
  jogador sem tom).
- **Variações guardadas** (`--variant ampla|forte|clara`) e mostradas em `docs/capturas_t324/variacoes_luz.png`, se o
  Marco preferir outra. 3D do duelo sem mudança (o rosto não estourava). Rede/protocolo: não mudam.

## 2026-11-06 · T-321 · T-308 etapa 2 ligada na corrida (combo, rival reage, pausa dramática, vibração)

- **Feito**: o combo de estilo, a pausa dramática e a vibração (peças da T-308 etapa 2/T-312) agora rodam na corrida
  de verdade, offline (`race_scene_3d.gd` → `RaceDopamine`) e online (o servidor `Room` conta). Números em
  `docs/BALANCEAMENTO.md` ("Combo de estilo..."), todos PROPOSTA do Claude, como já estavam no código.
- **HUD**: medidor COMBO do lado direito, logo abaixo dos relógios (`HudLayout.combo_at`): número dourado que pula a cada
  ponto, o motivo embaixo ("+3 RENTE!", "· TÚNEL x2"), brilho + "x10!" piscando nos marcos x5, x10, x15...; some quando
  não há corrente. No celular desvia do botão P (Passing) e fica 8% menor (escala 1,15 em vez de 1,25) para não encostar
  no aviso de evento. **Escolha do Claude**: corrente de x1/x2 perdida só some (sem "COMBO PERDIDO"); de x3 para cima
  aparece o aviso vermelho. O `StyleCombo` passa a mandar `combo_break` sempre (antes só de x3), senão o HUD ficava em x1.
- **Rival reage**: os gatilhos da T-312 (`retake`, `rival_close_pass`, `rival_scrape`, `rival_combo`) recebem os eventos
  de combo junto com os da corrida (offline e no servidor). **Mudança**: `rival_combo` agora em **x5, x10, x20, x30...**
  (antes x10, x20...), como pedido na T-321. "Falas fortes" desligado continua trocando as falas fortes
  (`VoiceBank.substitute`) e a raspada continua só com falas fortes.
- **Pausa dramática**: ao passar o rival da rota/chefe ou numa ultrapassagem "rentíssima" (< 0,45 m). Só apresentação:
  offline a cena só atrasa os ticks (cada tick continua igual, teste `test_combo_scene_t321`); online o tempo nunca muda
  (só o soco de câmera e a borda branca). Recarga 6 s.
- **Opções novas** (Configurações > Gráficos): "Combo de estilo na tela da corrida" (desligado: o medidor e os sons do
  combo somem, mas a corrente e o bônus continuam contando) e "Pausa dramática". Vibração = a opção que já existia
  (texto agora cita ultrapassagens e combo). Depuração: `--no-drama`, `--no-combo-hud`, `--combo-demo=N` (prints).
- **Bônus de estilo**: só na vitória e com teto (120 ¥/ponto do melhor combo, máx. 6.000 ¥), no pagamento. Offline a cena
  aplica no resultado antes do `apply_race_result`; online o servidor aplica no `Room._finish` (o perfil do servidor recebe).
- **Rede**: o servidor manda os eventos `combo` {truck, value, gain, why, very, tunnel} e `combo_break` {truck, value} no
  `s_events` (reliable, como os outros) e `style_best`/`style_bonus` no resultado. **Protocolo continua 30** (só tipos de
  evento e campos novos; cliente antigo ignora). Mas o combo online só aparece com o **servidor atualizado**; servidor
  antigo = corrida sem combo (sem erro).
- **Sons**: `combo_tick` (estalo de madeira, 0,12 s, 10 KB) e `combo_milestone` (sino + estalo, 1,0 s, 86 KB),
  sintetizados por `python -P tools/synth_t308_audio.py --only combo_tick,combo_milestone` (0 créditos ElevenLabs), em
  `game/assets/audio/sfx/ui/`. O tom do estalo sobe com a corrente.

## 2026-11-06 · T-314 · Editor de rivais (Modo Criador)

- **Feito**: editor de rivais só do dono do jogo (`docs/EDITOR_RIVAIS.md`): tela RIVAIS (lista de até 30, 20 no
  começo, semáforo dos 3 níveis), ficha, os 3 níveis do caminhão de cada rival editados NA PRÓPRIA GARAGEM, teste rápido,
  validador, JSON, desfazer/refazer, salvar automático, backup diário e "Congelar rivais" (`docs/REPORT_RIVAIS.md`).
- **Acesso** (pedido do Marco): `-- --creator`, ou numa build de debug Opções > Avançado > Modo Criador com código. As
  exportações Android/Windows/Server excluem `scenes/creator/*` e `scripts/creator/*` (dados de `data/rivals/` ficam).
  **Escolha do Claude (confirmar)**: o código é definido pelo próprio Marco na 1ª vez (mínimo 4 caracteres; só o hash
  SHA-256 vai para `settings.cfg`, nunca o código; vale até fechar o jogo). Nenhum código fixo no repositório.
- **Dados**: cada rival em `game/data/rivals/<id>/` = `rival.tres` (ficha, `RivalDef` com campos novos opcionais) +
  `nivel_1.tres`, `nivel_2.tres`, `nivel_3.tres` (`RivalLevelDef`, o MESMO formato do caminhão do jogador no perfil, sem
  custos). Migração feita uma vez (`tools_dev/migrate_rivals_t314.gd`): os 4 rivais com os 3 níveis IGUAIS ao caminhão
  da T-313 (o teste confere peça por peça); `part_ids`/`paint`/`part_style`/`body` do `RivalDef` ficam como caminhão de
  reserva (rival sem nível pronto). Arquivo solto antigo `data/rivals/<id>.tres` ainda carrega (`RivalCatalog`).
- **Regra de aparição** (pedido do Marco): contador por rival no save (`profile.rival_encounters`, campo novo; SAVE_VERSION
  continua 1). 1º encontro = Nível 1, 2º = Nível 2, 3º em diante = Nível 3; a etapa pode forçar um nível
  (`RivalDef.stage_levels`). **Escolhas do Claude (confirmar)**: (1) o encontro conta quando a corrida TERMINA (tela de
  resultado), vencendo ou perdendo; sair no meio não conta; (2) nível vazio cai no de baixo (3 → 2 → 1); nenhum pronto =
  caminhão de reserva do `RivalDef`; (3) o nível forçado fica na ficha do rival (não nos `.tres` da Campanha, que são
  regerados por `tools/gen_t313_campaign.py`).
- **Mecânica do nível**: nível que nunca trocou motor/turbo/escape usa a mecânica padrão dos rivais de antes (física
  igual à T-313). Trocar na MECÂNICA da garagem passa a usar `TruckConfig.apply` (motor escolhido + massa do modelo).
  As peças do rival na simulação agora vão na ordem "de fora para dentro" (`TruckConfig.OUTER_ORDER`), como o jogador.
- **Garagem do editor**: a garagem de verdade (`garage_screen.gd` estendida) com um perfil-sandbox no `GameState`
  (tudo liberado, sem custo, sem limite de dinheiro/Fama/peso; gravado em `user://creator/sandbox_profile.json`, nada
  para a rede). Os preços continuam aparecendo nos cartões (o dinheiro é infinito, nada é cobrado do jogador).
- **Validador** (`RivalValidator`): encaixes obrigatórios = para-choque da frente e de trás (**escolha do Claude**: os
  2 que todo caminhão do jogador já tem). Achado ao congelar: a grade do Ryū (`grille_panel_neon`) é das cabines planas
  HAYATE e o Ryū usa a cabine JAC, então ela nunca apareceu na corrida (a T-313 já pulava o que não cabia); os 3 níveis
  dele ficam "incompletos" até o Marco trocar a grade ou a cabine no editor.
- **Agressividade**: campo novo na ficha, gravado; a IA continua usando só a dificuldade (ligar a agressividade no
  `BotDriver` muda o equilíbrio: precisa do Marco).
- **Comparar com o meu caminhão**: tabela lado a lado de números (modelo, cabine, peças, massa, torque, 0–100, destaque);
  os dois caminhões em 3D lado a lado não foram feitos (proposta para depois, se o Marco quiser).
- **Rede/servidor**: o servidor online não tem rivais da Campanha (só bots sorteados); nada mudou na rede, **protocolo
  continua 30**. A regra de aparição é pura e lê os mesmos arquivos se um dia o servidor tiver rivais.

## 2026-11-06 · T-325 · Câmera de dentro da cabine (1ª pessoa)

- **Muda uma decisão antiga** (GDD "Câmera só externa, primeira pessoa descartada"): o Marco PEDIU a câmera de dentro
  (T-325). Agora existe, alternável com a de fora; a de fora continua sendo a padrão de um jogador novo.
- **Só visual local**: nada na simulação, na rede nem no servidor (o teste confere que `scripts/sim/` e `scripts/net/`
  não citam a cabine; protocolo continua 30). Código em `game/scripts/road3d/cockpit/`.
- **Como liga**: tecla **F**, direcional para cima no controle, ou o botão do volante (ao lado do ícone de câmera, PC e
  celular). Lembra a escolha (`Settings.cockpit_view`, seção `[camera]` do settings.cfg). Opções > Gráficos: "Começar a
  corrida dentro da cabine" e "Balanço da cabine" (Normal / Suave / Parado). **Escolha do Claude**: "Reduzir tremor"
  (acessibilidade que já existia) deixa o balanço no máximo Suave; "Parado" ignora até o balanço da carroceria.
- **Teclas dentro**: Q/E viram a cabeça ~62° para as janelas e os espelhos (sem sair da cabine); X olha para trás por
  fora (o olhar da T-241, não dá para ver nada atrás de dentro de um baú); C volta para a câmera de fora (a mesma de antes).
- **Cortes respeitados**: a abertura do duelo, o alinhamento, os cortes de largada/chegada/resultado, a câmera livre e as
  câmeras de demonstração continuam com o plano deles; a cabine só assume quando a câmera da corrida está no comando
  (inclusive na contagem curta).
- **Interior gerado por código** (zero arquivo novo no APK): o interior se monta pelas MEDIDAS do vidro de cada cabine
  (`sockets/*.json` → `measure.cab`), então chata/JAC/curta/Canter (painel japonês cinza), americana (painel marrom,
  relógios creme, capô comprido na frente) e HAYATE (painel grafite, relógios ciano) têm proporções e estilo próprios.
  Volante à direita (Japão). **Escolha do Claude**: luvas brancas de algodão (motorista profissional japonês) e mangas
  de jaqueta azul-marinho.
- **Peça de interior (encaixe "interior", uma por vez) vira 3D por dentro**: capitonê = estofado bordô com botões em
  painel/teto/portas/banco/aro do volante + linhas de neon rosa; cortina = bandô vermelho pregueado sobre o alto do
  para-brisa com cordão e pingentes dourados + cortinas franzidas nos pilares com laço dourado; lustre = lustre de
  cristal pendurado no meio da cabine que balança com curvas e freadas. Sem peça = cabine de fábrica. **Escolha do
  Claude**: com qualquer peça de interior a manopla do câmbio vira cristal e o emblema do volante dourado. A arte da peça
  colada no para-brisa (T-234) some só enquanto se está dentro (ela ficaria "dentro" da cabine 3D).
- **Painel ligado ao estado real**: velocímetro (km/h), conta-giros (até o corte do motor + margem), turbo (pressão do
  turbo da simulação), temperatura (saúde do motor: motor batido esquenta), ar do freio (cai nas freadas fortes) e
  combustível. **Honesto**: a simulação NÃO tem combustível; o ponteiro desce com o quanto da rota já foi feito
  (88% → 58%). Luzes: setas (no ritmo do pisca da T-170, pisca-alerta acende as duas), farol (noite/túnel), freio,
  motor (saúde < 45%) e Passing. Hodômetro é desenho fixo.
- **Volante e mãos**: o volante gira pela curva da pista, pela troca de faixa e pelo direcional na hora (até ~126°, as
  duas mãos ficam no aro); em cada troca de marcha a mão esquerda vai ao câmbio e volta (só se não estiver virando forte).
- **Espelhos**: os dois retrovisores laterais mostram a estrada de verdade (uma câmera pequena em cada espelho, imagens
  alternadas, ~12 por segundo cada), na posição do espelho de fábrica medido do modelo. Seguem a regra do retrovisor do
  HUD (R, toque, Opções; automático = desligado no celular abaixo da qualidade Alta): desligado, o vidro mostra um
  reflexo falso (degradê céu/estrada), sem custo. O retrovisor do HUD some enquanto se está dentro.
- **Balanço**: a câmera está presa à carroceria (balanço/inclinação/pancadas do RaceFeel e do ImpactFx) + inércia da
  cabeça nas curvas/freadas/acelerações + vibração leve de estrada e de motor + tremor das batidas.
- **Vidro do caminhão**: por fora o vidro é escuro de propósito (esconde a cabine vazia); por dentro ele some e entra uma
  película leve (reflexo do painel embaixo). Planos de dentro de alguns modelos (fundo escuro das cabines HAYATE) são
  cortados só enquanto se está dentro (`CockpitView.cull_mesh`).
- **Som**: dentro, o motor passa pelo barramento "EngineCab" (abafado, já existia para a cena de teste).
- **Custo medido** (PC, renderizador do celular, qualidade Média, noite, lustre, espelhos ligados): 554–577 chamadas de
  desenho por quadro dentro × 658–668 com a câmera de fora (o baú e o cenário perto saem da vista); +0,5 MB de textura
  (o mostrador é desenhado uma vez numa SubViewport), +2,8 MB de vídeo. Interior ≈ 15–25 mil triângulos, ~30 superfícies.
  **Falta medir no celular de verdade.**
- **No celular** o olhar fica 3,5° mais baixo (o HUD de toque cobre a parte de baixo da tela). Mesmo assim o velocímetro
  grande e a faixa de status do HUD cobrem o volante e o painel: **PRECISA DECISÃO** do Marco (proposta: esconder o
  velocímetro do HUD no celular enquanto se está dentro).

## 2026-11-06 · Refazer a UI com personalidade (T-328)
- O Marco mandou refazer as telas (começando por Vitória/Derrota, depois Garagem, Fretes, Diário e Opções), SEM japonês, com logos/marcas animados e "vida", e tirar a cara de IA, com a mesma personalidade do menu inicial. `docs/DIRECAO_UI.md` não existia: o especialista escreve a direção (a partir do menu T-300, da T-310 e dos materiais do jogo) para o Marco aprovar. Kit de UI próprio em game/scenes/ui/kit/, tema em game/data/ui/theme.tres, fontes OFL (Google Fonts), ícones de brasão desenhados como SVG próprio (sem letras japonesas). Não instalar skills/plugins de terceiros; usar as skills do projeto.
- **Fase 1 feita pelo especialista (2026-11-06), sem mexer na economia**: (0) auditoria (pagamento da vitória somando o
  bônus de Fama; tempos m:ss,cc no Diário/Fretes/Campanha; recordes impossíveis ignorados), commit de35c11b;
  (1) `docs/DIRECAO_UI.md` + 3 fontes OFL (Saira ExtraCondensed, Barlow Semi Condensed, Share Tech Mono), commit 6cf0674c;
  (2) kit de UI em `game/scripts/ui/kit/` + cenas em `game/scenes/ui/kit/` (17 peças), tema `game/data/ui/theme.tres`;
  (3) 16 brasões SVG próprios em `game/assets/ui/kamon/` (2 tamanhos, sem letras); (4) Vitória/Derrota/Tempo esgotado
  refeitas com o kit; (5) opção nova Opções > Gráficos "Reduzir efeitos da interface" (`Settings.fx_ui_reduce`).
- Decisões técnicas tomadas sem o Marco (confirmar): as fontes do kit **não** usam o NotoSansJP como reserva (a
  interface não tem japonês; a reserva deixava cada linha ~25% mais alta); o título em metal usa uma variação da fonte
  com menos sobra em cima/embaixo (`GoldText.tight_font`); os brasões grandes são importados a 2x e desenhados com
  filtro suave (o padrão do projeto é "Nearest" e o anel ficava serrilhado).
- Tela de resultado: a placa de aço **cai e balança** (0,5 s em vez de 0,3 s de entrada; a cerimônia continua < 3,5 s),
  o selo (medalha) gira e pousa com a fita da posição ("1º LUGAR" vai na fita, não numa placa separada), o carimbo
  PAGO / NÃO PAGO bate no recibo logo depois do dinheiro parar de contar (evento novo "hanko", som do taiko mais agudo),
  o CONTINUAR em neon acende piscando no fim. Os números do Desempenho contam enquanto aparecem. Nada recalculado.
- Economia ainda não feita (estrelas do trecho, anúncio para recuperar a carga): o espaço existe na tela e fica
  escondido por `ResultScreen.economy_slots = false` (o teste confere que fica escondido e que aparece com a flag).
- Diferenças do mock da seção 10 (para caber na altura de 540 da base e não cobrir números): DANOS foi para a coluna da
  direita embaixo do recibo (janela escura, não etiqueta de papel: "um material por nível"); o subtítulo FINANCEIRO do
  recibo saiu; o carimbo fica no alto do recibo, ao lado do título; botão GARAGEM não foi criado (navegação igual,
  pergunta 4 da seção 12 da DIRECAO_UI).
- **Parada para aprovação** (pedido do Marco): Garagem, Mercado de fretes, Diário e Opções só depois de o Marco aprovar
  a tela de VITÓRIA e a folha de brasões (`docs/capturas_t328/folha_marcas.png`).

## 2026-11-06 · Garagem refeita com o kit de UI (T-333 = T-328 fase 2, tela 1 de 4)
- O Marco aprovou a Vitória e os brasões da T-328 fase 1. A GARAGEM foi refeita só na camada visual (lógica, preços,
  peças, encaixes, prévia, modelos salvos e o editor de rivais iguais): placas de aço rebitadas nos 2 painéis, vidro de
  LCD nos grupos, etiqueta de papel com clipe na ficha, teclas de painel, brasões nas abas, neon só na ação principal,
  placas de madeira laqueada com o dinheiro/Fama/Destaque, as 3 fontes do kit, nada de japonês.
- Decisões tomadas sem o Marco (confirmar):
  1. Brasões das abas: MODELO = caixa (carga), DECORAÇÃO = estrela, MECÂNICA = velocímetro, REPARO = chaves cruzadas;
     título GARAGEM = roda; Destaque (placa de cima) = louro com roda. As subcategorias (Frente, Teto, Motor...)
     continuam com ícone de linha: não existe brasão para elas (ver pergunta no CONFERENCIA_MARCO).
  2. "Escolhido" = tecla afundada + letras douradas + lâmpada verde acesa no canto (abas, vista da câmera, padrão das
     luzes, buzina, voz, opções de cor/LED/posição). Subcategorias e seletor do encaixe sem lâmpada (só afundada e
     dourada), por espaço na coluna.
  3. Ficha: miniatura numa vitrine de vidro + ETIQUETA DE LOJA de papel presa por clipe com o nome e o PREÇO em número
     de painel (vermelho sem saldo; "Fama necessária" quando falta Fama); INSTALADA / NÃO CABE viram carimbo na
     etiqueta (o carimbo bate na hora em que a peça é instalada). A ficha técnica do caminhão atual é um documento
     impresso. Números das seções (Dados, Comparado ao atual, Resumo) em LCD âmbar/verde/vermelho.
  4. Neon = só a ação principal da ficha (COMPRAR E INSTALAR, INSTALAR, USAR, REPARAR TUDO, CARREGAR MODELO,
     PERSONALIZAR): um neon por tela; tubo apagado quando não dá (sem saldo/Fama); acende piscando ao escolher um item
     novo (com "Reduzir efeitos" só acende em rampa).
  5. Dia/Noite virou o interruptor de metal NOITE (alavanca em cima = noite); "Ver em movimento" é tecla com lâmpada.
  6. Lista de encaixes (toque no nome do encaixe) rola sozinha quando não cabe e nomes longos quebram em 2 linhas:
     a barra de baixo nunca sai da tela (PC 16:9, 1366x768 e celular 20:9).
  7. Os símbolos ✔ ✓ ✕ ◉ ◀ ▶ ☀ ☾ ← → saíram da garagem (as fontes do kit não têm esses desenhos e não têm fonte
     reserva): lâmpadas e ícones no lugar. Textos sem símbolo: `garage.decal_x` ("Posição (esquerda / direita)"),
     `garage.preview_day/night`, `garage.see_day/night`. O teste `test_garage_t333` acusa caractere sem desenho.
  8. Entrada da tela: as 2 placas entram pelos lados e assentam, o topo desce e a barra de baixo sobe (~0,5 s);
     "Reduzir efeitos": só aparecem. Sem brilho de seleção com "Reduzir efeitos".
  9. A garagem do editor de rivais (T-314) usa o mesmo visual (título em ouro, placas de madeira com os números do
     nível). `GarageStyle.box` agora desenha vidro do kit: a lista de rivais do editor também ficou com esse vidro.
- Diferenças do mock da seção 10 da `docs/DIRECAO_UI.md`: (a) só as 4 abas têm brasão (não há brasão de teto,
  lateral...); (b) o Destaque da peça fica no LCD de "Dados", não na etiqueta (a etiqueta fica com nome e preço);
  (c) cores = amostras de laca (sim), mas as opções de LED/posição são teclas com lâmpada, não `MetalSwitch` (o
  interruptor tem ~180 de largura e não cabe 2 por linha na ficha); só NOITE é interruptor.

## 2026-11-07 · Mercado de fretes refeito com o kit de UI (T-334 = T-328 fase 2, tela 2 de 4)
- Só a camada visual: contratos, sorteio do quadro, carga, peso, capacidade, motivos (baú pequeno, precisa de baú,
  rival recusa), trechos bloqueados por Fama, ATUALIZAR, ACEITAR e o caminho até a corrida continuam os mesmos
  (`GameState`/`Contracts` não mudaram). Mesmo idioma da Vitória e da Garagem (T-333), reaproveitando `GarageKit`,
  `GarageKeys`, `GarageKitBars` e `GaragePreviewUi.make_tappable` (nada copiado).
- Decisões tomadas sem o Marco (confirmar):
  1. Duas placas de aço como na garagem: à esquerda o **QUADRO DE FRETES** (lista com rolagem por toque), à direita a
     **FOLHA DE FRETE** do contrato escolhido. Cada contrato é uma **etiqueta de carga de papel presa com 2 tachinhas
     de latão** (pictograma impresso da carga, carga · peso, origem › destino, trecho · cenário · SÓ BAÚ, valor em
     número de painel, km · prazo, carimbo vermelho FRÁGIL / PESADA / PERECÍVEL).
  2. **Um neon por tela**: antes cada linha tinha o seu ACEITAR rosa; agora só a folha da direita tem ACEITAR (neon).
     Para não perder o "um clique": tocar/clicar numa etiqueta **escolhe** (a folha muda); **Enter/A na etiqueta aceita
     direto** (o foco do teclado/controle já escolhe, igual ao ACEITAR da linha antiga); o neon aceita a escolhida. No
     celular/mouse aceitar passou a ser 2 toques (etiqueta + ACEITAR). Se o Marco preferir 1 toque, dá para pôr um
     botão pequeno em cada etiqueta (mas aí deixa de ser "um neon por tela").
  3. "Escolhida" = a etiqueta sai um pouco da fila (para a direita), fica mais clara (por cima das outras) e a lâmpada
     verde ao lado dela, na placa, acende (nunca só cor). Começa escolhida a primeira que pode ser aceita.
  4. Contrato que não pode ser aceito: etiqueta mais apagada, o motivo impresso em tinta vermelha (BAÚ PEQUENO,
     PRECISA DE TANQUE, RIVAL RECUSA) e o neon apagado na folha; a fala do rival e o que ele exige (Fama/destaque)
     aparecem embaixo da folha com lâmpada âmbar (antes ficavam dentro da linha, deixando-a alta).
  5. Folha de frete = papel com o clipe de aço da etiqueta da garagem, girado 1,2° (como uma folha posta no balcão):
     título, carimbo do tipo de carga, brasão do cenário (onda = litoral; estrada = cidade e montanha, porque não há
     brasão de cidade/montanha), ORIGEM › DESTINO, Distância, Prazo, Peso (vermelho se passar da capacidade) e VALOR.
     Embaixo, com lâmpada âmbar, o que o tipo de carga faz na corrida (texto que já existia, `cargo.trait.*`) ou, se
     o rival recusa, a fala dele e o que exige. A folha fica numa rolagem própria (se um texto longo não couber, rola
     ali dentro) e o ACEITAR fica fixo embaixo: a barra de baixo nunca sai da tela (960x540 e celular 20:9).
  6. Trechos ainda bloqueados por Fama: janela de vidro escuro (não é botão) com o brasão do cenário, nome, rival,
     melhor tempo em LED verde, valor apagado e o cadeado + "20 FAMA" em LED vermelho, sob a placa gravada TRECHOS
     BLOQUEADOS.
  7. Topo: marca CD + faixa MERCADO DE FRETES em ouro com o brasão da moeda; placas de madeira CAMINHÃO (modelo ·
     até N t), DINHEIRO e FAMA. Barra de baixo: VOLTAR e ATUALIZAR em teclas, a foto do chefe (T-301, igual) e o visor
     ÚLTIMO ENTREGUE (lâmpada verde, origem › destino, "pago 18.700 ¥").
  8. Entrada igual à da garagem (placas pelos lados, topo desce, barra sobe); trocar de contrato = a folha aparece
     rápido e o carimbo bate; ATUALIZAR = as etiquetas novas aparecem uma a uma. "Reduzir efeitos": só aparecem.
  9. A seta "→" das cidades virou uma seta desenhada (as fontes do kit não têm "→"); o texto `market.last` (com "→")
     deixou de ser usado. Faltava o texto `market.needs.tank` (aparecia "market.needs.tank" na etiqueta do diesel):
     agora "SÓ TANQUE" / "TANK ONLY".
- A foto do chefe (`RivalPortrait`, T-301) não foi mexida: é a mesma peça do menu e da Campanha e já é madeira
  laqueada com moldura dourada; as letras dela ainda são da fonte antiga (Rajdhani).

## 2026-11-07 · Diário de direção refeito com o kit de UI (T-335 = T-328 fase 2, tela 3 de 4)
- Só a camada visual: o que o Diário mostra vem de `DrivingDiary.rows()` (igual: nome, melhor tempo m:ss,cc da T-328,
  melhor posição, situação) e do perfil (`routes_done`, Fama, dinheiro), que só é lido; o save não muda (o teste
  `test_diary_t335` compara o perfil antes/depois). Mesmo idioma da Vitória, Garagem e Fretes, reaproveitando
  `GarageKit`, `GarageKeys`, `GarageKitBars` (a entrada animada aceita tela com uma placa só) e `FreightKit`.
- Decisões tomadas sem o Marco (confirmar):
  1. Uma placa de aço só (a tela tem uma lista): REGISTRO DE TRECHOS = a **página pautada de um caderno de bordo**
     (papel creme, margem vermelha dupla, pautas a cada 26 px, lombada de laca com pesponto dourado à esquerda; a
     capa de laca da proposta virou a lombada, porque dentro do aço só vai papel ou vidro). Pautas vazias completam a
     página (com 3 trechos a página fica quase vazia; é o caderno ainda sendo preenchido).
  2. Cada trecho = uma entrada de 2 pautas: brasão do cenário na margem (onda = litoral, estrada = cidade/montanha,
     como nos Fretes), nome, e embaixo uma linha pequena **cenário · km · rival** (dados que já existiam no trecho e
     no mercado), melhor tempo e melhor posição em número de painel, e a situação como **carimbo**: VENCIDO em tinta
     vermelha, ABERTO em tinta escura; o bloqueado é cadeado + BLOQUEADO + a Fama pedida ("60 FAMA") em tinta
     vermelha (antes: "Bloqueado (falta Fama)").
  3. Resumo do motorista nas **placas de madeira do topo** (TRECHOS VENCIDOS 1/3, DINHEIRO, FAMA), como nas outras
     telas; a frase "1 de 3 trechos vencidos · Fama · Saldo" saiu (a chave `diary.summary` ficou sem uso).
  4. **Sem neon** no Diário: nenhuma ação é a que a tela convida (VOLTAR é tecla; NOVA CARREIRA apaga o perfil).
  5. NOVA CARREIRA = peça nova do kit `SafetyKey`: tecla vinho com **tampa de plástico vermelho** e alça zebrada
     (amarelo/preto). Um aperto levanta a tampa (lâmpada vermelha acende) e já abre a confirmação: o número de toques
     é o mesmo de antes (tecla + confirmar). Cancelar fecha a tampa e o foco volta para a tecla (antes o foco se
     perdia). Alternativa não feita: 1º toque só abre a tampa, 2º toque pede a confirmação (3 toques no total).
  6. A **confirmação de NOVA CARREIRA** também foi para o kit (`CareerConfirm`): placa de aço, pergunta em letra
     condensada, aviso em vidro com lâmpada vermelha, CANCELAR com o foco (a tecla segura) e SIM, RECOMEÇAR em tecla
     vinho com lâmpada vermelha, sem neon. A lógica (novo perfil, caminhão do menu, volta ao menu) continua no
     `main_menu.gd`, igual.
  7. Entrada: a placa entra pela esquerda (a mesma da garagem), o topo desce, a barra sobe; depois as entradas são
     "escritas" uma a uma e cada VENCIDO bate na página com um taiko leve (~1 s). O primeiro toque/tecla mostra tudo
     pronto (pulável). "Reduzir efeitos": só aparecem em ordem, sem pancada nem som do carimbo; a tampa só abre/fecha.
- Textos novos (pt/en): `diary.won_plate`, `diary.board`, `diary.count`, `diary.stamp_locked`.

## 2026-11-07 · Opções refeitas com o kit de UI (T-336 = T-328 fase 2, tela 4 de 4)
- Só a camada visual: as opções, a ordem dentro de cada assunto, os valores padrão (`settings.gd` não mudou), as chaves
  do `settings.cfg` e o que cada opção faz são os de antes; cada mudança continua gravando na hora. O teste
  `test_options_t336` confere cada interruptor/tecla/LED contra a propriedade do Settings e que só abrir não muda nada.
  Reaproveita `GarageKit`, `GarageKeys`, `GarageKitBars` (título, entrada) e a `SafetyKey` do Diário.
- Decisões tomadas sem o Marco (confirmar):
  1. Abas numa placa de aço à esquerda, em teclas com **ícone de linha** (não há brasão de controle/tela/som na folha);
     a escolhida afundada, dourada, lâmpada verde. Brasão só no título (engrenagem).
  2. Conteúdo em **grupos com nome** (plaquinha de latão gravada + vidro): textos novos `options.grp.*` (15, pt/en).
     Dentro dos grupos a ordem das opções é a de antes, com 3 trocas de lugar para juntar por assunto: "Mostrar FPS"
     foi para Tela; os 3 "Reduzir..." (clarões, tremor, efeitos da interface) para Conforto; "Volume das vozes" para
     Volume, junto com música e efeitos.
  3. Liga/desliga = `MetalSwitch` com o texto ao lado (tocar no texto também vira); os efeitos da corrida em 2 colunas.
  4. Volumes e tamanho dos botões = `LedSlider` (peça nova: o mesmo HSlider por baixo, arrastar e setas funcionam) +
     teclas - / + de um passo + o % no painel.
  5. Qualidade e dificuldade dos chefes = `LevelSelector` (peça nova: blocos de LED acesos até o nível; dificuldade em
     verde/âmbar/vermelho; o escolhido com a barra dourada). A "chave giratória de 4 posições" da proposta não foi
     feita: os blocos cabem melhor no celular e mostram o nome de cada nível.
  6. As outras escolhas (eram listas que abriam: OptionButton) viraram **teclas lado a lado** (até 3 por linha; som do
     motor e câmera em 2 linhas de 3). Mesmos valores, um toque a menos, nada de lista por cima da tela.
  7. APAGAR PERFIL = `SafetyKey` (tampa): 1º toque levanta a tampa e troca o texto para "TOQUE DE NOVO PARA CONFIRMAR",
     2º toque apaga (2 toques, igual antes).
  8. Sem neon (nenhuma ação é "a" da tela). Na pausa da corrida a pista fica escurecida (NIGHT 72%) atrás das placas;
     no menu o cenário 3D aparece como nas outras telas.
- Para as capturas: `--pause-options` (com `--paused`) abre as Opções na pausa (`race_scene_3d.gd`).

## 2026-11-08 · T-337 · Pinturas exclusivas do Chefe 1 (as 4 imagens do Marco para o caminhão do Ryū)

- As 4 imagens de `docs/Referencias/chefe_01/Chefe1 - Imagens do Caminhão` viraram **3 peças** (o encaixe Mural é UMA
  peça com um desenho em cada lado, como todos os murais desde a T-232): `mural_ryu_t337` (esquerdo = `Esquerdo.png`,
  direito = `Direito.png`), `rearpaint_ryu_t337` (`Traseiro.png`, olho do dragão) e `roofpaint_ryu_t337` (`CIma.png`).
- **Trava** = o mecanismo da T-313: `PartDef.reward_of = "boss_kanto"` + as 3 no `reward_part` da etapa `ch1_boss_ryu`
  (fonte `tools/gen_t313_campaign.py`). Não se compram; vêm de graça na 1ª vitória contra o Ryū. Na garagem o cartão
  agora mostra cadeado + "Vença Ryū" (antes mostrava o preço e só a ficha dizia o motivo; vale também para as 2 do
  Dragão de Naniwa). Quem já tinha vencido o chefe ganha as 3 uma vez ao abrir o jogo (`CampaignProgress.ADDED_REWARDS`
  + `given` no perfil: vendida não volta). O **modo de teste** do Marco (T-268) agora libera as peças de chefe (antes
  ficavam travadas mesmo nele). No Modo Criador (T-314) a garagem do rival já tem todas as peças: dá para pôr as 3 no
  caminhão do chefe.
- **Escolha do Claude (encaixe das laterais)**: as imagens são 3:2 e o baú é 3,5–4:1; um recorte simples cortaria o kanji
  ao meio. Esquerdo: faixa de cima (cabeça, lua, pagode) **espelhada** para o dragão olhar para a frente do caminhão
  (no lado esquerdo a frente fica à esquerda da imagem; como desenhado ele olharia para trás) e o kanji 龍 recortado e
  colado **sem espelho**, menor, na ponta da frente. Direito: faixa do kanji 決意 alargada só nas bordas. Assim o lado
  de cada imagem é o que o Marco deu, o dragão olha para a frente e nenhum kanji fica espelhado. Para voltar ao "como
  desenhado" (dragão olhando para trás): `mirror: False` e `paste.x` em `COMPOSE["ryu_left"]`.
- Teto: a imagem já é 1:3 e fica **em pé** (sem o giro da T-299): cabeça na frente, 力 atrás (opção `roof_upright`).
- Preço/Destaque = PROPOSTA (`docs/BALANCEAMENTO.md`, T-337): mural 60.000/+46, traseira 30.000/+26, teto 24.000/+20.
- O caminhão do chefe **não mudou** (continua com o Dragão de Naniwa); ver pergunta ao Marco.
- Ferramenta: `import_murais_t299.py` passou a só escrever o nome pt-BR que FALTA (antes revertia os 4 nomes de traseira
  oni que a T-309 limpou de kanji). Peso ETC2 +1,29 MB. Bots/rivais não usam: protocolo igual. APK novo para ver no celular.

## 2026-11-08 · T-338 · O 2º nível do deque (deque em cima do deque) passou para a Segunda parte do teto

> **Revertida em parte na T-352 (2026-11-09)**: a seção própria "2º NÍVEL" saiu; os deques viraram cartões normais
> da lista da Segunda parte do teto. O lugar (Segunda parte do teto) e as regras abaixo continuam.

- **Pedido do Marco**: "na decoração teto, em Deque frontal, pegar todas as opções do nível dois e colocar junto com a
  segunda parte do teto, e retirar esta compra do nível dois no Deque frontal".
- **Leitura adotada (a mais simples para o jogador)**: a lista de compra "2º NÍVEL" (outro deque em cima do deque instalado)
  saiu da ficha do Deque frontal e virou uma **seção da lista do encaixe Segunda parte do teto**, logo abaixo dos 4 baús/
  cilindros, com o título "2º NÍVEL: DEQUE EM CIMA DO DEQUE" (cada opção com miniatura, COMPRAR / PÔR EM CIMA / TIRAR DE
  CIMA; o que está em cima agora vem primeiro, com anel dourado). Assim tudo o que disputa o 2º nível fica num lugar só.
  Alternativa descartada: transformar cada deque em mais um cartão do encaixe roof_box; isso mudaria o encaixe da peça
  (`andon` → `roof_box`), o save e a rede, e a ficha/prévia de deque teria que aprender um "modo 2º nível".
- **Nada muda por baixo**: mesma conta de encaixe (`GameState.stack_candidates`, `StackFit`/`stack_fit.json`, `stack_max_y`,
  caixa sobre canhões e vice-versa), mesmo lugar no perfil (`andon_top`), mesma ação de rede (`install_top`), mesmos
  preços/Fama, mesma regra da T-282 (o 2º nível é um só: pôr um deque em cima tira o baú/cilindro e vice-versa; os dois
  continuam comprados). Save antigo com deque no 2º nível continua valendo (aparece aceso na lista nova). **Protocolo
  não muda** (continua 30).
- Avisos novos: na ficha do Deque frontal instalado (que aceita peça em cima), uma linha "2º nível ...: TETO > Segunda
  parte do teto"; na ficha vazia da Segunda parte do teto, "No 2º nível agora: <deque>"; na ficha de um baú/cilindro não
  instalado, "Instalar tira do 2º nível o deque <nome>"; sem deque instalado, a seção diz para instalar um deque frontal.
- Prints `bash tools/capture_t338.sh [PASTA] [1600x900 1200x540]` → `docs/capturas_t338/` (flags novas da garagem
  `--left-scroll=end|N` e `--right-scroll=end|N`). Testes `-- --only=roofbox_t338` (e `deck_stack`).

## 2026-11-08 · T-339 · Placas no início e no fim do teto da carga + caminhão de fábrica com imagens vazias

- **Pedido do Marco**: "Andon Painel tá errado; teria que ter uma opção onde você pode colocar as placas na carroceria em
  cima, como tinha antes, no início e fim da carroceria, só que em cima; criar algumas placas diferentes, com neon, cores e
  até luz; e as imagens ilustradas da carroceria não estão vazias como padrão".
- **Lugar novo "Placas do teto da carga"** (`cargo_sign`, DECORAÇÃO > TETO, vai com a CARGA): placa/andon em pé sobre o teto
  do baú, logo atrás da borda da frente e logo antes da borda de trás (onde ficavam os andons de fábrica 銀河丸/街道爆走 que a
  T-272 tirou do padrão). Encaixe medido por caminhão a partir do teto já medido por raios (`roof_paint`), entre os
  foguetes e depois das faixas do contorno do teto (`blender/scripts/lib/t339_cargo_sign.py`, chamado pelo
  `build_sockets.py`; nos JSON atuais aplicado por `python -I tools/gen_t339_sockets.py`, só acrescentou a chave nova em 32
  arquivos). Só **baú fechado** (baús, Canter, alumínio, baú rosa); graneleira, Lona verde, caçamba e tanque não têm teto:
  a loja diz "só para baú fechado", como foguete e contorno do teto.
- **Escolha adotada (a mais simples)**: UMA peça por caminhão, e a ficha escolhe onde ela aparece: **FRENTE**, **TRÁS** ou
  **AS DUAS** (padrão, como os andons antigos), grátis, com prévia antes de comprar (mesmo mecanismo do POR CIMA/POR BAIXO
  da T-282: estilo `pos`, ação `set_part_pos`). As placas têm as duas faces iguais (o letreiro lê certo de frente e de
  trás; a de trás gira 180°). Alternativa se o Marco quiser placas DIFERENTES na frente e atrás: dois lugares ("frente" e
  "trás") com cada placa comprada para cada um (o dobro de peças na loja).
- **5 placas novas** (desenho nosso, `blender/scripts/build_t339_parts.py`): Andon clássico (lâmpadas no topo), Placa
  neon (moldura e barras de neon), Letreiro de lâmpadas (moldura de cinema), Placa tripla com artes (ondas e cerejeiras),
  Andon em arco (neon no arco e asas). Letreiro trocável (atlas dos deques), cor L/R e cor do LED/neon pela ficha, como nos
  deques; quebrada fica torta e apagada. Japonês só no letreiro (arte do mundo); textos da interface em pt/en.
  Preço/peso/Destaque = PROPOSTA (`docs/BALANCEAMENTO.md`, T-339).
- **"Andon painel grande" saiu** (`andon_big_panel`, RetiredParts): estava na lista do Deque frontal mas montava no painel
  de trás do baú. Quem tinha recebe o preço cheio (42.000 ¥) de volta, como na T-215/T-272 (P1 a). A buzina musical 2 que ela
  trazia continua escolhível na seção BUZINA.
- **Imagens da carroceria vazias no padrão**: (1) as miniaturas de MODELO > Carga e Cabine eram de 29/10 (antes da T-272
  etapa 2) e mostravam mural sol/montanha, andons, luzinhas, neon e placa: refeitas com o caminhão de fábrica limpo; (2) a
  graneleira vinha com o mural de fábrica (sol, montanha, ondas) nas 3 tampas: **sem escolha agora = cor lisa**; o mural de
  fábrica continua como opção na ficha de cada tampa (quem escolheu fica com ele). Conferido no jogo: baús, Canter, alumínio,
  Lona verde, tanque, caçamba e graneleira de fábrica sem nenhum desenho no mural (só a cor da pintura).
- **Pergunta ao Marco (não mudado)**: o baú rosa ainda vem com a **gueixa** como peça de fábrica (decisão P5 da T-272: é a
  identidade desse caminhão de homenagem). Manter, ou vender o baú rosa limpo (a gueixa grátis na loja para quem quiser)?
- **Rede: protocolo 31** (lugar e peças novas no descritor e na massa; estilo `pos` com front/rear/both; peça retirada;
  tampa sem escolha = cor lisa). Bots/rivais: sem as placas novas.
- Prints `bash tools/capture_t339.sh [PASTA] [1600x900 1200x540]` → `docs/capturas_t339/`; testes `-- --only=cargo_sign`.

## 2026-11-08 · T-340 · Modo das luzes (fixas/sequencial) na ficha de cada peça + cor e modo no neon de chão

- **Pedido do Marco**: "sobre as luzes dos neon se elas são sequências ou mesmo fixa, quando for instalar a peça a opção da
  luz ficar lá e não em um contexto da decoração, é uma função dos itens instalados; e os Neon de Chão ter a opção de mudar
  as cores e também se eles vão ser luz fixa ou sequencial".
- **O modo das luzes agora é de CADA PEÇA**: toda peça com luz (as 128 da oficina com LED/neon, as clássicas com
  lâmpadas coloridas e o retrovisor com o LED ligado) ganhou na ficha, logo abaixo da cor dos LEDs/neon, a linha **"Modo das
  luzes"** com 4 teclas: FIXAS, SEQUENCIAL, ALTERNADO, RESPIRANDO. **De graça**, vale só para aquela peça, muda na hora no
  caminhão do palco. Fica no estilo da peça (`part_style[id].pattern`; fixas = sem a chave). Peça sem luz não mostra nada.
- **A seção DECORAÇÃO > LUZES saiu** (era um padrão só para o caminhão inteiro). O `profile.light_pattern` continua
  existindo só como "padrão do caminhão" para quem não escolhe por peça: luzes que sobraram no modelo de fábrica, rivais e
  bots (cada rival/bot continua com um padrão, como antes). A ação de rede antiga `set_light_pattern` continua aceita.
- **Save antigo** (migração no carregar e no servidor, idempotente; `SAVE_VERSION` igual): se o perfil tinha um padrão
  diferente de "fixas", toda peça do jogador que tem luz e ainda não tinha modo próprio fica com ele (instalada ou guardada)
  e o padrão do caminhão volta a "fixas" (peça comprada depois começa fixa). O perfil do Marco estava em "Respirando": as
  peças dele com luz abrem em RESPIRANDO, cada uma trocável na ficha.
- **Neon de chão (as 5 peças)**: cor e modo na ficha. As 4 da T-291 já trocavam de cor (são da oficina); o **neon de chão
  original** (`underglow_neon_dx`, peça clássica que só tinha ciano) ganhou a **mesma grade de 11 cores de luz, com o mesmo
  preço** das outras peças de neon (voltar ao ciano é de graça). Lista em `PartLights.RECOLOR` (só ele; as outras clássicas
  têm várias cores de lâmpada e não entraram).
- **Sequencial de verdade no neon de chão, sem pesar**: a conta do padrão virou uma função só (`LightPatterns.PATTERN_FN`),
  usada pelas lâmpadas e também pela **mancha de luz no asfalto** (`AccessoryGlow`): no sequencial uma onda de luz corre ao
  longo do caminhão no tubo E no chão, alinhadas; alternado e respirando também valem para o chão; freando tudo fica fixo e
  vermelho (como antes). Funciona em todos os desenhos, inclusive no **tubo contínuo** (a conta é por pixel, pela posição ao
  longo da peça: não precisa de lâmpadas separadas). Custo: um material por cor × modo usado no caminhão (nada de luz real
  nem script por lâmpada). Pequena melhora junto: o sequencial também abre do centro para as pontas (|x|), então numa peça
  larga (deque, viseira) a luz corre de lado em vez de piscar toda junta.
- **Rede: protocolo 32** (estilo `pattern` no descritor: os outros jogadores veem o modo de cada peça, o que antes não
  acontecia com o padrão geral; ação nova `set_part_pattern`; `set_part_light` aceita o neon original). Bots: sem mudança.
- Prints `bash tools/capture_t340.sh [PASTA] [1600x900 1200x540]` → `docs/capturas_t340/` (flags novas da garagem
  `--part-mode=id:modo`, `--part-light=id:papel:luz`, `--shot-seq=N:ms`). Testes `-- --only=light_modes_t340`.

## 2026-11-08 · T-347 · Som próprio de cada escapamento + motor mais real (pedido do Marco) — A CONFERIR PELO MARCO

- **Pedido**: "queria sons únicos por escapamento colocado, não apenas estética, mas ter um som diferente ... teria algo a
  mais que poderia ter o som mais real, quando acelera, troca de marcha, quando chega".
- **Medido antes de mexer** (`tools/audio_t347_compare.py`, mesmo caminhão e roteiro): os 4 escapes da oficina diferiam
  entre si só **0,36 dB** em média (bandas + brilho) — quase o mesmo som; os 4 escapamentos altos não mudavam nada.
- **Escolha do Claude (A CONFIRMAR)**: o escapamento alto (DECORAÇÃO, encaixe `exhaust_stacks`) agora TEM SOM e **soma** ao
  escape da oficina (MECÂNICA): o da oficina é a "base", o alto muda o timbre por cima. 4 × 5 = 20 sons diferentes. Sem
  mudar preço, torque nem Fama das peças (só som). Alternativa se o Marco preferir: o escapamento alto substituir o som do
  escape da oficina (um ou outro).
- **Como**: perfil por escapamento em `game/data/audio/exhsnd_*.tres` (`ExhaustSoundDef`, índice `exhaust_sounds.tres`):
  tom (grave/corpo/rouco/ar), abafador (passa-baixa fechado na lenta e aberto no pé no fundo, com ressonância), aspereza,
  nível do ronco aberto, volume, turbina, "vruum" da pisada e estalos (quantos, quanto tempo, família: estalo
  "pop" / seco "crack" / grave "bwap", chance de estalar na troca). Aplicado com efeitos do próprio Godot num barramento do
  escape (`EngineExh`) por onde passam os loops do diesel; turbina e chacoalho ficam fora. Nenhuma gravação nova: 5
  estalos sintetizados por código (`tools/synth_t347_sfx.py`, licença: nossa).
- **Valores**: escape padrão quase igual ao aprovado (sem EQ, abafador quase aberto, sem estalos); reto = rouco com
  aspereza, estalo seco, turbina +1,5 dB; chaminés = +4 dB de grave, abafador fechado na lenta que abre ao pisar, "bwap";
  cromado cortado = os mesmos estalos "pop" que o Marco gostou (T-197) + brilho + estalo na troca. Altos: cromados (grave
  e encorpado, bwap leve), J âmbar (abafa agudos, "buzina" nos médios, borbulha), dupla neon (mais corpo e volume),
  lateral tripla (rasgado, estalo seco). Os da T-298 mantidos: padrão −10 dB de ronco aberto só no jogador, turbina
  simples −3 dB, V8 de turbina dupla igual.
- **Realismo** (`EngineEvents`, puro e testado; vale para todos os escapes): "vruum" ao pisar (abafador abre mais e a
  carga sobe por ~0,45 s); o ronco abre com acelerador e giro; ao tirar o pé, primeiro estalo logo em seguida e depois
  espaçados (só nos escapes que estalam); troca de marcha = corte de torque + chance de estalo + assobio da turbina cai e
  volta + "pssh" baixo (−14 dB) se a turbina estava cheia (só no jogador); redução = blip (acerta o giro); lenta "viva"
  (±0,6% de tom, devagar); ao parar depois de andar a lenta cai 3% e assenta; cabine = o escape vai abafado e os
  estalos 5 dB mais baixos; **túnel** = eco do concreto ligado ao entrar (reverb no PC, 2 ecos curtos no celular),
  desligado fora (sem custo).
- **Rede**: o descritor já leva as peças; os outros jogadores ouvem o escapamento alto de cada um. **Protocolo igual (32).**
  Rivais offline: o escapamento alto que o rival mostra é o que se ouve; sem nenhum, 40% sorteiam um só no som.
- **Modos**: vale em Loops (padrão), Gravação real, Sintetizador e Mistura. **Antigo (ElevenLabs) exatamente igual.**
- **Armadilha medida**: o EQ do Godot com tudo em 0 dB **não é neutro** (EQ10 +3,26 dB plano, EQ6 +0,9..+2,6 dB);
  compensado (`ExhaustFx.EQ10_OFFSET_DB`/`EQ6_OFFSET_DB`) e o escape sem tom não leva EQ. Primeira gravação saiu 2,5 dB
  mais alta por isso (refeita). Além disso o **tom não muda o volume**: o EQ desconta o quanto o grave/rouco somaria
  (`ExhaustSound.eq_loudness_db`, pesos da energia do diesel medidos) e a diferença de volume entre escapes vem só do
  `gain_db` do perfil, ajustado para ficar perto do nível de antes: reto +2,8, chaminés +3,7, cromado +2,7 dB sobre o
  padrão; altos: cromados +1,5, J âmbar +0,5, dupla neon +3,5, lateral tripla +2,0 (somam ao escape).
- **Custo (medido no PC do Marco; `tools/bench_t347_fx.ps1`, 24 cadeias × 2 rodadas, tempo de CPU do
  processo)**: os efeitos rodam na linha de áudio do Godot (C++), não no quadro do jogo. PC (EQ10 + abafador + aspereza):
  0,094 ms por quadro; no túnel +0,05 (reverb). **Celular (versão leve): sem a aspereza** (era 3/4 do custo: 0,079 ms;
  o rouco vem de mais "bark" no EQ, `ExhaustSound.without_drive`) = EQ6 0,023 + abafador 0,004 = **0,027 ms** por quadro no
  PC (~1/3 do sintetizador leve da T-220, 0,09 ms); no túnel +0,008 (2 ecos). Estimativa no celular 4–6× = 0,11–0,16 ms
  na linha de áudio. Rivais: 1 barramento fixo por combinação de escape perto (EQ6 + abafador, sem aspereza); escape
  padrão sem barramento. Lógica por quadro em GDScript (`EngineEvents` + abafador): 0,006 ms no PC
  (`tools_dev/bench_engine_events_t347.gd`). Barramento sem som não custa (o AudioServer pula).
- **Resultado medido** (`docs/audio_t347/analise.txt`): diferença entre os 4 escapes da oficina 0,36 → **1,41 dB**; altos
  0 → 0,81 dB; o som abre mais com o acelerador (brilho acelerando/lenta 1,2–1,3 → 1,45–1,7); volume de cada escape ±0,6 dB
  do de antes. Para ouvir: `docs/audio_t347/README.md` (antes × depois, mesmo caminhão e roteiro; cena de teste com a linha
  "Escapamento alto" e "Dentro de um túnel"; na garagem, OUVIR também na ficha dos escapamentos altos).
- **Pendente do Marco**: (a) escapamento alto SOMA ao escape (feito) ou SUBSTITUI; (b) "pssh" da turbina em cada troca
  (feito, −14 dB; caminhão diesel de verdade quase não tem válvula de alívio: dá para tirar); (c) ainda mais real só com
  gravações de verdade de escapes diferentes (CC0, o Marco baixa ou autoriza baixar; ver `docs/AUDIO_FONTES.md`).

## 2026-11-08 · T-348 · Interior da cabine mais real (linha Euro Truck) + mãos e volante dos modelos do Marco

- **Decisão do Marco (2026-11-08)**: quer OS DOIS jeitos de interior, sóbrio (Euro Truck) e enfeitado (dekotora), porque
  no futuro vai customizar o interior por dentro. Feito: **base sóbria = padrão de fábrica**; o estilo dekotora vem das
  3 peças de interior que já existiam (capitonê, cortina, lustre), que agora repintam **regiões** (`CockpitTrim`:
  painel, topo do painel, moldura, forro, porta, encosto da porta, banco, lateral do banco, piso, volante, beliche).
  Cada região tem material próprio e a função já aceita trocas por região (`overrides`), sem a tela de customização ainda.
- **Uma base só para as 7 cabines**: kit de peças feito no Blender (`build_t348_interior.py`, sombra ambiente gravada nos
  vértices) colocado por código nas medidas de cada cabine (`CockpitProps`). Todas as 7 ficaram no nível novo.
- **Composição das referências** (`Interior_caminhão_*.jpg`, só referência, nada copiado): relógios em tubos fundos com
  aro cromado, console erguido ao lado dos relógios virado para o motorista (tela, rádio, 2 fileiras de teclas, ar
  condicionado, saídas de ar), volante com barra de botões, painel em dois tons (escuro do lado do motorista, claro do
  passageiro), moldura imitando madeira (japonesas e americana; alumínio escovado nas HAYATE), costura em losango nos
  bancos (americana e HAYATE; tecido nas japonesas), porta com encosto de tecido, apoio de braço, puxador, bolsa e
  alto-falante, para-sol, retrovisor interno com amuleto 交通安全 (só no mundo), celular com mapa, papéis do frete,
  lenços, café em lata, CB, alça na coluna, adesivos no para-brisa, palhetas, luz de teto, beliche com cortina nas
  cabines-leito. **Ficou de fora** (não aparece da posição do motorista e custa no celular): porta-objetos do teto,
  pedais, console entre os bancos e o banco do motorista.
- **Luz**: um shader só para o interior inteiro (sem soluço de compilação por material): sol só entra pelas janelas
  (mancha de sol no painel, assoalho na sombra; a sombra real continua desligada dentro), sombra ambiente da cabine,
  luz rebatida de dia, luz do painel e luz de teto fraca à noite (luzes falsas, sem nó de luz), para-brisa com poeira
  fora do arco das palhetas e reflexo do painel, vidro sobre os relógios.
- **Câmera**: olhar 3° mais baixo (−4° → −7°) para o miolo do volante, as mãos e o painel aparecerem (pedido "parecer
  mais real"). **Escolha do Claude**; se o Marco preferir a estrada como antes, é um número (`CockpitLayout.PITCH_DEG`).
- **Mãos**: do modelo `hand.fbx` do Marco (declarado livre por ele), dedos fechados no aro pelos ossos, 1.600 triângulos,
  luva branca nossa (escolha da T-325 mantida), espelhada para a mão esquerda; mesma pose no câmbio. Torso/braço do
  modelo não foi usado (só a manga aparece na 1ª pessoa).
- **Modelos de IA (Tripo) do Marco**: o **volante** serviu de base (1,44 milhão → 3.200 triângulos, girado para a barra
  ficar de 3 a 9 horas como na referência, textura 4096 → 512 px; o ARO é pintado pelo jogo, região "volante",
  customizável). O **painel** NÃO serviu (malha derretida de uma van, volante à esquerda, 402 pedaços, 17.755 bordas
  abertas; prints em `docs/capturas_t348/tripo/`): só referência. Origem e pendência de licença em
  `docs/CREDITOS_INTERIOR_T348.md`.
- **Celular**: Baixa mais simples (sem textura de detalhe, só cowl, porta, banco, para-sol e retrovisor). Orçamento e peso
  medidos no LOG da T-348. Só visual local: nada na simulação, na rede ou no servidor (protocolo continua 32).

## 2026-11-09 · T-352 · Deques do 2º nível viram itens normais da Segunda parte do teto (reverte a seção da T-338)

- **Pedido do Marco**: na garagem, os deques do 2º nível passam a ser itens normais da lista "Segunda parte do teto",
  com os mesmos cartões das outras peças, **sem** cabeçalho "nível 2" e **sem** botões à parte.
- **Reverte a forma da T-338**: a seção "2º NÍVEL: DEQUE EM CIMA DO DEQUE" (lista própria com COMPRAR / PÔR EM CIMA /
  TIRAR DE CIMA) saiu. Cada deque que cabe em cima do deque instalado é agora um cartão da mesma grade dos 4 baús/
  cilindros (depois deles), e a ficha da direita é a mesma das outras peças: COMPRAR E INSTALAR, SÓ COMPRAR, INSTALAR,
  VER NO CAMINHÃO / VOLTAR AO ATUAL, REMOVER, VENDER, cores/luzes, comparação. Para esse deque "instalar" = pôr em cima
  do deque frontal e "remover" = tirar de cima (continua comprado). O deque de cima aparece INSTALADO e já vem escolhido
  ao abrir a lista quando não há baú/cilindro.
- **Continua valendo (nada muda por baixo)**: mesma regra de encaixe (`GameState.stack_candidates`, `StackFit`, só os
  que cabem), mesmo lugar no perfil (`andon_top`), mesma ação de rede (`install_top`), mesmos preços/Fama, o 2º nível é
  um só (deque em cima tira o baú/cilindro e vice-versa; a ficha avisa o que sai). Saves antigos valem. **Protocolo 32
  igual.** A alternativa descartada na T-338 (mudar o encaixe da peça para `roof_box`) continua descartada: a ficha
  decide o papel do deque pelo encaixe aberto (`GarageDeckStack.is_top_item`).
- Melhorias juntas: a prévia do deque de cima mostra o deque EM CIMA (e tira o baú), e a prévia de um baú/cilindro
  agora tira o deque de cima (antes os dois apareciam juntos). Sem deque frontal (ou com um que não aguenta outro em
  cima) a ficha vazia da Segunda parte do teto explica por que não há deques na lista.
- Testes `-- --only=roofbox_t352` (novo) e `roofbox_t338` (reduzido ao que continua valendo).

## 2026-11-10 — T-351: mãos do motorista na câmera de dentro (pedido do Marco: "arrumar a mão do motorista")

- **O que estava errado (achado nas 7 cabines)**: (1) o `hand.fbx` chega no Blender com outra pose gravada nos ossos e o
  build fechava os dedos por cima dela: a ponta dos dedos atravessava o aro (até 1,7 cm para dentro) e a palma afundava;
  (2) o `hand.fbx` é mão ESQUERDA e o jogo o tratava como direita: as duas mãos apareciam trocadas (espelhadas);
  (3) o aro do volante de IA virou uma faixa achatada (6,6 cm de largura × 1,5 cm de grossura, torta) no lugar do tubo
  redondo de 4,2 cm pedido na T-348: os dedos passavam por dentro dela e a mão "flutuava" por cima; (4) a manga ia até
  um ponto que não era o punho da luva e ainda tinha um punho branco do código saindo de lado; o cotovelo ficava fixo.
- **Decidido (especialista, sem mudar design)**: mão refeita na pose de repouso, como mão direita, em pegada de força
  (aro na diagonal da palma, polegar ao longo do aro, cada falange encostando no tubo, nada por dentro); o aro do volante
  passa a ser um tubo redondo do jogo (0,021 m, mesma região/material "wheel", costura) e o miolo do modelo (cubo, barra,
  botões) continua; a mão gira até 30° em volta do aro para o antebraço vir de baixo; a manga sai do punho da própria
  luva e o cotovelo acompanha o volante por alcance de 2 ossos. Mesmo arquivo (`hand_t348.glb`), mesmo orçamento (1.600 tri).
- Alternativa descartada: só empurrar a mão para fora do aro no jogo (não resolve mão trocada nem a faixa achatada).

- T-353 (2026-11-11): quando a simulação para no fim da corrida (chegada, tempo esgotado ou resultado online), todos os caminhões ficam estacionados com `RaceSim.park_all()` (velocidade 0, motor na lenta, sem acelerador/turbo; posição e marcha mantidas). A parada continua seca; frear suave até parar seria outra tarefa.

- T-364/T-365/T-366 (2026-11-11), personagens 3D da Meshy:
  - **Retrato = imagem, nunca o 3D.** Sempre que o jogo mostrar um retrato de personagem (diálogo, duelo, mapa, lista), usa a
    imagem de conceito gerada na Meshy (mais detalhe), recortada em busto 4:5, 512×640, em `game/assets/ui/portraits/<id>.png`
    (`CharacterPortrait`, ferramenta `game/tools_dev/make_portraits_t366.gd`, originais em `docs/Personagens/`). O 3D só aparece
    no mundo (garagem, campanha, cena de teste). O retrato do Rival 1 (foto do 3D, T-301) fica como está.
  - **Gerar personagem para rig sempre com os braços afastados** (A-pose ou T-pose, mãos fora do bolso, `pose_mode: "t-pose"`,
    topologia limpa `meshy-t2.5` ~15 mil triângulos + textura `meshy-n1`). O primeiro mecânico foi gerado com a mão no bolso
    e saiu fundido ao corpo: a roupa rasgava em todo clipe, e refazer os pesos no Blender piorou. Solução: mesma imagem em
    A-pose e 3D novo (59 créditos).
  - Esqueleto da Meshy em centímetros (Skeleton3D com escala 0,01): props presos com `BoneAttachment3D` precisam compensar a escala
    (`CharacterProp` já faz; deslocamentos em metros).
  - Animação "comer" feita por script (IK de 2 ossos em Python, `tools/meshy/make_eat_clip.py`): o "comer" por texto e o "beber"
    da biblioteca da Meshy não levavam a mão à boca.

- T-367 (2026-11-11): **chefes e demais personagens não ganham animações 3D**: o rosto muda por imagem. Cada um tem 5 retratos
  (neutro, falando, ganhou, perdeu, bravo; imagem para imagem na Meshy a partir da imagem de conceito, busto 3:4 → 4:5, 512×640,
  `game/assets/ui/portraits/<id>[_expressão].png`). `CharacterPortrait.expression_path(id, expr)` escolhe; `taunt` mostra o rosto de
  "ganhou" e `confident`/`neutral` o rosto calmo (nomes do diálogo da T-313); `for_result(id, won)` para o fim da corrida.
  Só o mecânico tem 3D (garagem/campanha). Originais em `docs/Personagens/` ficam fora do Git (77 MB); regerar com
  `tools_dev/make_portraits_t366.gd`.

- T-368 (2026-11-11), mecânico no jogo: **campanha** = ele debruçado sobre o mapa da mesa (ciclo mapa/comer/parado, aceno e olhar para a câmera
  quando ela chega); **garagem** = foto dele falando (imagem, nunca o 3D) com falas por contexto, mais o 3D andando numa elipse em volta do
  caminhão. Regras: nunca fica entre a câmera e o caminhão; só anda com a interface completa (qualidade Baixa ou "Reduzir efeitos da interface":
  só parado/comendo); voz é opcional (arquivo `mechanic_<id>.ogg`; sem ele a fala só aparece escrita). Clipes que a biblioteca da Meshy não tem
  (comer, olhar o mapa, acenar na altura do ombro) são feitos por script (IK de 2 ossos), 0 créditos. O "beber" da biblioteca levava a mão à testa e
  foi descartado; o "comer" agora leva a mão à boca (punho 1,455 m, dedos na altura da boca).

- T-369 (2026-11-11), Campanha com história: o capítulo 1 (Kantō) passa a ter **7 chefes em sequência**, "a Dinastia Cromada": 1 Ryū (o que já
  existia), 2 Reika (punk), 3 Gen (veterano gordinho), 4 Yuma (jovem da madrugada), 5 Kikuno (gueixa), 6 Tōdō (terno), 7 Shishido (o Oyabun, Yakuza,
  o último). As 3 etapas com rivais comuns saíram da Campanha (os rivais `rival_coast/urban/mountain` continuam nos fretes e na corrida rápida).
  O mecânico Oyassan é o fio da história (foi um dos Sete). Detalhes e todas as falas: `docs/CAMPANHA_HISTORIA.md`.
  - **Ao fim da corrida** (tela de resultado, canto inferior esquerdo, `ReactionBox`): ganhou = o chefe fica **bravo** e depois **sério**, dizendo que
    "nos vemos de novo"; perdeu = ele debocha (rosto de quem ganhou). A história continua depois, na tela da Campanha (`outro_win` / `outro_lose`).
  - **O protagonista é escolhido pelo jogador** (Kaito ou Aiko) na 1ª vez que abre a Campanha (`ProtagonistPicker`, salvo em `profile.protagonist`);
    as falas dele(a) mostram o rosto escolhido (talk / win / lose) e não têm palavra de gênero.
  - A Fama e o Destaque que cada chefe exige crescem (0/0, 15/25, 35/50, 60/80, 90/110, 130/140, 180/180): **proposta**, ajuste em
    `tools/gen_t369_rivals.py`. O Ryū não exige nada (a Campanha abre jogável); quem recusa manda o jogador aos fretes ganhar Fama.
  - Quem tinha progresso nas etapas antigas: só o Ryū (`ch1_boss_ryu`, mesmo id) conserva a vitória; os outros chefes são novos.
  - Os chefes 2 a 7 usam caminhões "legados" (peças e cores no `rival.tres`); o Modo Criador pode refiná-los depois.

- T-370 (2026-11-11), VOZES dos personagens: **a rever depois**. O Marco vai escolher na biblioteca do ElevenLabs a voz de cada personagem e aí os personagens
  passam a falar as falas deles (campanha, garagem, resultado). Até lá: chefes só com as falas de voz genéricas que já existem (onde o sentido bate) e o
  mecânico só com texto (`docs/AUDIO_MECANICO.md`). Nada a fazer no código quando as vozes chegarem além de gerar os arquivos e ligar os ids.
- T-370 (2026-11-11), FASE = DURAÇÃO DA MÚSICA: (1) a duração nunca é digitada, vem do arquivo de áudio; (2) a pista é calibrada acrescentando ou cortando trecho **no fim** da rota (repetindo trechos simples dela), nunca esticando tudo, para não desalinhar túneis, eventos e cenário; (3) tempo de referência = duração − 12 s (configurável), limite da corrida = referência × 1,25 (config da fase, sem ligar à economia); (4) **regra do Marco**: acabou a música e o jogador não chegou = a música termina, não repete, não pune; fica só o ambiente (que já toca baixo por baixo); (5) a fase aponta UM personagem do registro (`characters/`), escolhido no editor, e vale na corrida, no briefing e na tela de resultado; (6) só a campanha offline usa a pista calibrada, o online continua como era; (7) música mais curta que o mínimo de uma rota não fecha em ±3% (o editor/ferramenta avisam); (8) "últimos 20% da pista = trecho final da música" vem da calibração (o bot de referência chega 12 s antes do fim); a música não é esticada para acompanhar o jogador.
- T-371 (2026-11-11), **PAUSA da pista = música**: até o Marco dizer qual música toca em qual fase, a corrida usa a pista natural e o prazo da própria rota, sem música de fase e sem placa de duração (`StageDef.ACTIVE_IN_RACE = false`). Dados, calibração, editor Fases e personagem por fase continuam funcionando. Para voltar: pôr `true`, trocar as músicas em `tools/musicas.csv` e rodar `bash tools/recalibrar_tudo.sh`.

## 2026-11-11 — Vozes: as 5 atuais são do jogador (T-376)
- As 5 vozes/arquétipos que já existem continuam e passam a ser as que quem joga escolhe para o próprio personagem.
- Vozes de chefes e rivais: o Marco ajusta os áudios e informa qual voz é de quem; só então escrevemos as frases novas.
- Enquanto isso, o mapeamento voz → personagem e as vozes novas ficam como provisórios.

## 2026-11-12 — Rivais com 2 níveis e banco de vozes de chefe/rival (T-375)
- **Rivais com 2 caminhões (ajuste do Marco ao prompt 21)**: Nível 1 (inicial) e Nível 2 (final, o "ultra"). 1º encontro = Nível 1;
  do 2º em diante = Nível 2; o chefe pode ser forçado ao Nível 2 no duelo final (nível forçado por etapa ou o nível da aba Fases).
  `RivalCatalog.LEVELS = 2`; fichas `rival.tres` + `nivel_1.tres` + `nivel_2.tres`; o contador de encontros do save não mudou
  (`profile.rival_encounters`), só a regra. O texto original do prompt 21 não está no repositório: a referência atualizada é
  `docs/EDITOR_RIVAIS.md` (seção 11).
- **Migração 3 → 2** (`tools_dev/migrate_rivals_t375.gd`, uma vez): novo N1 = antigo N1; novo N2 = antigo N3 se estava pronto, senão o
  antigo N2. **Proteção acrescentada** (não estava no pedido): se o antigo N2 estava vazio e o N3 tinha peças, fica o N3 mesmo incompleto,
  para nunca jogar fora trabalho do Marco por um detalhe do validador. Backup completo antes (`user://backups/rivais_3para2_<data>/`:
  JSON com os 3 níveis + cópia dos `.tres`); o descartado está em `docs/REPORT_RIVAIS.md` (seção "Migração 3 → 2 níveis"). Nível forçado
  3 vira 2. JSON exportado antes (3 níveis) importa pela mesma regra.
- **Vozes: papel de cada voz** (`VoiceDef.uso`): as 17 vozes de hoje (5 arquétipos) são as vozes de **jogador** (o jogador escolhe na
  garagem para Kaito/Aiko), com falas e áudios intactos (`data/voices/voices/`). Vozes novas: 7 de **chefe** (uma exclusiva por chefe) e
  10 de **rival comum** (podem repartir), em `data/voices/<voz>/voz.tres`, todas **PROVISÓRIAS, "aguardando o Marco"**: o Marco ajusta os
  áudios e diz qual voz é de quem; só então as falas próprias (e as 3 exclusivas de chefe: entrada, derrota, vitória) serão escritas.
  Nenhuma frase nova foi escrita; o perfil das vozes novas usa o texto base do banco de 30 falas.
- **Mapeamento voz → personagem continua o da T-370 (vozes de jogador) e é PROVISÓRIO**: nenhum chefe recebeu voz nova automaticamente; o
  editor avisa ("voz de jogador, provisório"; "chefe sem voz") e deixa trocar na ficha (grava o rival e o personagem ligado). Bots
  sorteados e o jogador só usam vozes de jogador (`VoiceBank.voice_ids()` = só as de jogador; `all_ids()` = todas; o servidor e a garagem
  aceitam só voz de jogador para humanos). Protocolo de rede igual.
- **Pós-processamento por voz** (`fx_pitch` = AudioEffectPitchShift, `fx_speed` = velocidade), travado em ±10% no código. Usado no editor
  (barramento `EditorVoice`); na corrida fica para quando as vozes novas tiverem áudio.
- **Legenda "japonês · romaji · português" no EDITOR**: exceção do Modo Criador à regra da T-309 (sem escrita japonesa na interface). O
  japonês mostrado é o DADO da fala (vem de `data/voices`), nunca texto de UI: os arquivos de i18n e as telas do jogo continuam sem
  japonês (o teste `test_i18n_t309` não olha `scripts/creator/`, que nem vai para os builds de lançamento).
- **Dialetos**: tudo que é dialeto (hoje `aniki_m40` em kansai-ben; nas provisórias: Kansai, Kyoto, Hiroshima, Tōhoku, Hakata, Nagoya)
  fica marcado em `docs/REVISAO_JAPONES.md` para a revisão de nativo. O dialeto de Hiroshima no rascunho do Oyabun é só sugestão.
- **Volume do editor**: barramento próprio `EditorVoice` (manda direto para o Master, fora das opções de volume do jogo), valor em
  `user://creator/editor_audio.cfg`.

## T-380 — Campanha oficial de 12 fases, chefes renomeados, música por fase, chuva com raios (2026-11-13)

Pedido do Marco. Decidido por ele: os 7 nomes novos; a tabela das 12 fases (rota, hora, clima, chefe, nível, música); fase =
música + 5 s; fases 11 e 12 com caminhão de nível único e só depois de vencer 1 a 10; músicas do Suno (plano pago, direitos dele).
Decidido pelo Claude (confirmar):
- **Ids novos + aliases**: personagens `daigo_tanaka`, `reika_nakamura`, `takeshi_mori`, `ren_kurogane`, `miyuki_kanzaki`, `renji_kuroda`,
  `daichi_shirogane`; fases `f01`..`f12`. Tabela `IdAliases` (`game/scripts/data/id_aliases.gd`) leva o save antigo (ch1_boss_* → fNN; o
  antigo chefe 6 = f11, o 7 = f12; ryu → daigo_tanaka...) e `CampaignProgress.upgrade_ids` renomeia as chaves do save uma vez (`campaign.ids = 2`).
  **Ids de rival (pastas `boss_kanto`, `boss_punk`...) e ids de peça com `ryu` (= "dragão": murais T-232/T-313/T-337) NÃO mudaram**:
  são nomes de pasta/arte, mexer neles quebraria saves e modelos salvos. O teste de busca tem a lista de exceções.
- **Margem somada**: tempo de referência = duração + 5 s (a T-370 usava duração − 12 s). Tolerância da calibração: ±2 s (era ±3%).
- **Calibração por fase, no FIM da rota**: as retas e curvas acrescentadas são cópias das da própria rota (densidade igual), túneis,
  pontes e trechos de 2 faixas não mudam de lugar. Para caber em música mais curta (viaduto, f02/f08), a pista pode terminar ANTES de um
  evento fixo (obras no km 5,5): o evento sai daquela fase. O `RouteDef` compartilhado nunca muda (`extra_length_m` em cada `StageDef`).
- **Revanches 6 a 10** com falas novas (tools/campaign_story_t380.py); a fala final da fase 5 passou a anunciar as revanches e a da
  fase 10 leva ao Renji Kuroda. Fama exigida 100–120 e prêmios 76–90 mil (PROPOSTA, entre a 5 e a 11).
- **Seleção de fase**: dá para escolher e correr de novo uma fase vencida (sem prêmio). Antes só existia a revanche do último chefe.
- **Climas só da Campanha**: `day_rain` e `dusk_rain` (`RaceClimate.CAMPAIGN_IDS`); a corrida rápida e as salas online continuam com os 4.
- **Rival de nível único**: campo `RivalDef.levels` (1 ou 2); editor "Níveis"; sem Nível 2 e sem aviso de "nível 2 mais fraco".
- **Chuva**: raios, trovão, gotas e limpador são só apresentação (RNG local de cada cliente, nada na simulação nem na rede). Sons da chuva
  sintetizados (não havia `amb_rain_loop`).
- **Nomes de caminhão** trocados por conflito: Naniwa Ryū-maru → Naniwa Tatsu-maru; Kurogane-maru (Yakuza) → Shirogane-maru.
- **Figura da Reika restaurada**: a alteração não commitada do Marco no `boss_punk/rival.tres` (nome "Reika Nakamura") tinha apagado
  `figure = "boss_punk_goth"` (o menu Figura do editor só listava "rival1"); a figura voltou e o menu agora lista as figuras de retrato.

## 2026-11-13 · T-381 · Correções de encaixe das peças (parte 2 da auditoria T-373)

Pedido do Marco: corrigir as peças soltas, enterradas ou atravessadas medidas na T-373, sem mudar modelo, preço ou forma de obter peça.
Detalhes e números: `docs/AUDITORIA_PECAS.md`, seção 8. Decidido pelo Claude (confirmar):
- **Tabela de ajuste fino `PartNudge`** (`game/assets/vehicles/dekotora/truck/part_nudge.json`, medida pelo `gen_part_nudge_t381.gd`):
  no máximo 8 cm por peça, e só entra na tabela se a peça passa a encostar sem entrar na lataria. Peça que já estava certa não muda.
- **Suporte pequeno de fábrica dentro de uma peça encostada é escondido**, do mesmo jeito que o espelho e o para-lama de fábrica
  (`PartSnap.hide_boxes`, aplicado no `TruckNode._refresh_stock`). Só some o que a lataria tem inteiro dentro da peça; a peça não muda.
- **Teste de sobreposição aceita só `ok` ou `encosta`** (nem enterrada, nem solta, nem atravessando), com exceções por projeto
  listadas na seção 8.2 do relatório (clássicas, rodas, neon de chão, peças com encaixe a medir de novo). Cada exceção tem o motivo escrito no teste.
  Peças clássicas e neon de chão continuam como estão até o Marco decidir (seção 8.6).

## 2026-11-13 · T-386 · Neon de chão rente à carroceria; canhões do deque e `csign_classic` maiores (decisões 2 e 3 da auditoria)

Respostas do Marco às decisões 2 e 3 da `docs/AUDITORIA_PECAS.md` (seção 6). A decisão 1 (peças clássicas) continua aberta.
Nenhum modelo, preço, ganho ou forma de obter peça mudou. Detalhes e números: `docs/AUDITORIA_PECAS.md`, seção 9.
- **Neon de chão T-291 sobe até encostar no fundo da carroceria** (3 mm abaixo do fundo medido por caminhão: 0,84 m nos
  grandes, 0,95 no Canter; antes ficava 5–8 cm solto, com o topo abaixo do eixo). Cada desenho encosta pelo topo dele, então o
  tubo/LED continua por baixo do canal (fio de luz visível de baixo) e a mancha no asfalto continua. Decidido pelo Claude
  (confirmar): o que fica mais baixo que o fundo na linha (para-lama de fábrica, tanque, travessa) corta o neon ali, em vez de o
  neon descer — **o neon ficou ~23% mais curto em média**; e a linha subida vai 8 cm mais para dentro (0,28 m da face da saia)
  para não cruzar as saias clássicas.
- **Canhões do deque: os canhões se afastam para os lados** até a fileira ter a largura dos deques de caixa (sem crescer cada
  canhão). Decidido pelo Claude (confirmar): afastar em vez de engordar mantém altura, fundo, deque de 2 níveis e caixa do encaixe
  iguais. Na americana fica em 0,64 da cabine, igual aos deques de caixa ali (teto curto, T-214).
- **`csign_classic` cresce 1,25× na largura e na altura** (campo `sign_grow` no catálogo), a espessura fica. Decidido pelo Claude
  (confirmar): 1,25× é o máximo sem passar da altura da caixa do encaixe (0,70 m) e sem esticar o desenho; fica 1,41 m de largura,
  perto do `csign_marquee` (1,43), um pouco menor que a `csign_neon` (1,53).

## 2026-11-13 · T-382 · Tetos raros do deque frontal (3 peças fora da loja, liberadas só no editor de rivais)

Pedido do Marco: três tetos novos com silhueta própria (torii dourado, leque de ondas e pagode), para os chefes. Detalhes e números: `docs/AUDITORIA_PECAS.md`, seção 10. Decidido pelo Claude (confirmar):
- **Fora da loja**: `PartDef.shop_hidden = true` e `unlock_flag = "rare_roofs_t382"`. `GameState.all_parts()` só lista a peça com a flag ligada (`PartUnlocks`, `scripts/data/part_unlocks.gd`, lista `EDITOR_FLAGS`). `GameState.can_buy` recusa sempre, também no modo de teste e no servidor. Só o editor de rivais liga a flag (`RivalSandbox.enter`; `leave` desliga).
- **Sem economia**: raridade `rara`, preço 0, destaque 0, Fama pedida 0, sem `reward_of` e sem `factory_of` (ninguém as obtém ainda). Preço e forma de obter ficam para quando a economia descongelar (pendência do Marco).
- **Campo `rival_exclusive`** (id do rival dono), vazio nas três por enquanto. `RivalExclusive` (`scripts/data/rival_exclusive.gd`) mostra "Exclusiva de <rival>" no cartão e na ficha, e dá avisos no editor de rivais (peça de um rival instalada no nível de outro; dois itens exclusivos do mesmo rival no mesmo encaixe; dono que não existe). Os avisos **não bloqueiam** o nível: o validador e o salvamento (T-375) não mudaram.
- **Raridade rara com moldura neon** no cartão da garagem (`GarageCards.NEON_RARITIES`, só visual). Decidido pelo Claude (confirmar): a moldura vale para TODA peça rara, inclusive as 37 que já estavam à venda. Pendência do Marco.
- **Animações próprias das luzes**: cada lâmpada leva a sua fase na UV.x do modelo, e o shader lê essa fase (`LightPatterns.SIGNATURE_FN`, índices de `LightPatterns.SIGNATURES`: wave = 4, sequence = 5, tiers = 6). Torii com onda de um lado ao outro; leque com as bordas acendendo em sequência; pagode com cada andar na sua cor e fase. Mesmo custo de um material comum, sem script por lâmpada. A peça com animação própria não mostra a escolha de modo na ficha.

## 2026-11-13 · T-389 · Peças clássicas com substituta saem da loja (decisão 1 da auditoria, opção a)

Resposta do Marco à decisão 1 da `docs/AUDITORIA_PECAS.md` (seção 6): opção (a). Detalhes, tabela das 23 e testes: seção 11.
- **Saíram da loja 11 clássicas** que têm substituta da oficina no MESMO encaixe: `kw_bumper`, `kw_grille`,
  `grille_frame_chrome`, `kw_visor`, `visor_basic`, `visor_gold_lights`, `skirt_chrome`, `skirt_light_bar`, `side_bumper_dx`,
  `underglow_neon_dx`, `kw_exhaust_stacks` (lista `RetiredParts.T389`, com as substitutas em ordem). Os `.tres`, modelos e
  miniaturas ficam no projeto (saves antigos, rede, preço do reembolso). Revoga a regra da T-291 "o neon de chão de hoje
  continua à venda" (os novos acrescentavam; agora substituem).
- **Saves antigos não quebram** (`LegacyParts`, `game/scripts/data/legacy_parts.gd`): backup do perfil em
  `user://backups/t389/`; em toda montagem (em uso, guardadas, modelos salvos) a clássica vira a substituta que deixa
  aquele caminhão com a mesma cara (aparecia → a 1ª que cabe; estava só guardada → a 1ª que também não cabe); reembolso do preço cheio de loja de cada clássica que o jogador tinha, uma vez só (registro `legacy_t389` no
  perfil); aviso discreto na garagem. Decidido pelo Claude (confirmar): **a substituta vem de graça onde a clássica estava
  montada** (e nos modelos salvos de uma clássica comprada), além do reembolso — sem isso a montagem teria peça que o jogador
  não tem (o descritor da rede exige posse). Clássica só comprada (sem montagem): só o reembolso.
- **Peça de fábrica**: decidido pelo Claude (confirmar): o `fb_basic` **continua com o mesmo id, preço (¥8.000), peso
  (120 kg), durabilidade e destaque** e só troca de modelo: do clássico `fb_standard_chrome` para o `fb_smooth_chrome` da oficina
  (encaixe medido em cada cabine). Assim nenhum save, bot, rival ou modelo salvo muda e a física do caminhão novo é a mesma.
  Efeito visível: o para-choque simples fica igual ao "Cromado liso" (¥36.000, 350 kg, mais durável e com mais destaque) e
  perdeu as lampadinhas do clássico. `rb_basic` não é clássica (já tem encaixe medido) e não mudou.
- **Ficaram (decisão do Marco depois)**: os 5 degraus (`steps`: não há degrau da oficina; a escada é outro encaixe) e as
  6 rodas/calotas (aceitáveis, por cima da roda de fábrica). Não foram refeitos.
- Protocolo de rede igual (nenhuma ação nova; os ids continuam existindo).

## 2026-11-14 · Escopo da demo e recompensas do Renji e do Daichi (decisão do Marco)
- A **demo terá só 3 a 4 chefes** (quais ainda não foram escolhidos). **Renji Kuroda (f11) e Daichi Shirogane (f12) não estarão na demo.**
- Os itens extras que esses dois vão dar além da pintura ficam **para depois** (o Marco ainda vai pensar em peças novas). Por enquanto só a pintura, liberada com 1 vitória nos dois (os outros 5 chefes: 2 vitórias).
- Nada é tirado do jogo completo por causa da demo. Pendente: escolher os 3 a 4 chefes da demo.

## 2026-11-14 · Peças exclusivas do Renji e do Daichi (T-399, decisão do Marco)
- Entram na fila já, junto com o resto (depois da T-397 e da T-398, que mexem no mesmo catálogo). Modelo: Opus (Fable só se o estilo não bater).
- Estilo: **Daichi (yakuza)** com dragão, incluindo complemento do baú na parte do teto; **Renji** com "algo novo e épico que ainda não exista no jogo". Ao menos 1 peça por tipo de encaixe para cada um; lote 1 com os encaixes principais para o Marco aprovar o estilo antes do resto.
- Os dois continuam fora da demo.

## 2026-11-14 · T-397 · Pinturas do caminhão da Reika Nakamura + regra das pinturas de chefe (2ª vitória)

- As 4 imagens do Marco em `docs/Personagens/Reika Nakamura - Gotica/Pintura do caminhão/` viraram **3 peças** (o encaixe
  Mural é UMA peça com um desenho em cada lado): `wall_reika_gatos` (esquerdo = `gothic_cat_left_1536x512.png`, direito =
  `gothic_cat_right_1536x512.png`), `wallrear_reika_urso` (`gothic_bear_rear_768x640.png`) e `wallroof_reika_urso`
  (`gothic_bear_top_320x960.png`, em pé: lua na frente, caveira atrás). Nomes: "Nakamura · Gatos de pelúcia (laterais)",
  "Nakamura · Ursinho do torii (traseira)", "Nakamura · Ursinho da caveira (teto)" (en: "Nakamura · Plush cats (sides)" etc.).
  Grupo **Wallpapers** (um filtro "Reika" pediria mais uma tecla na barra de grupos; não foi feito).
- **Sem espelho e sem recorte nosso**: cada lado usa a imagem que o Marco deu, inteira (o rosto do gato da direita olha
  para trás do caminhão, como desenhado). A textura é a própria imagem (mesmo tamanho); o encaixe é o de sempre por
  caminhão (estica até 25% e corta só a sobra da borda em baú mais comprido; faixa 20:1 nas tampas da graneleira).
- Fluxo reexecutável: `python -I tools/import_murais_t299.py` agora varre também cada
  `docs/Personagens/<nome>/Pintura do caminhão` (md5; idempotente; o nome em inglês da tabela vai para o `en.json` se faltar).
  Texturas em `game/assets/vehicles/dekotora/paint_t397/`. Peso ETC2 **+1,68 MB** (Git +1,15 MB).
- **Regra do Marco (2026-11-14)**: toda pintura de chefe é **lendária** e só sai depois de **vencer o chefe pela 2ª vez**
  (o 2º encontro, a revanche f06–f10). Renji Kuroda (f11) e Daichi Shirogane (f12) têm um encontro só: **1 vitória**
  (decisão do Marco). Implementação (Claude): reaproveita o prêmio de chefe da T-313/T-337 (`PartDef.reward_of`, cadeado
  na garagem, `can_buy` recusa, modo de teste libera, editor de rivais tem tudo) e o `given` do save; a contagem usa o
  `won` que o save já guarda por fase (fases de chefe DIFERENTES do mesmo rival; repetir a f02 não conta). Campo
  `RivalDef.reward_wins` (padrão 2; `boss_suit`/`boss_oyabun` = 1) e `RivalDef.win_rewards` (lista de outros itens
  "part:<id>"/"mech:<id>", vazia: os extras do Renji e do Daichi ficam para depois). Cartão: "Vença Reika Nakamura pela 2ª
  vez". As peças vêm de graça na vitória (como as da T-337); o resumo do prêmio da fase e a tela do fim mostram.
- **Mudou para o Daigo** (a regra vale para toda pintura de chefe): as 5 pinturas dele (2 do Dragão de Naniwa + 3 da
  T-337) saíram do prêmio da f01 e vêm na revanche f06. Quem já as tinha continua com elas; quem venceu só a f01 e ainda
  não tinha recebido passa a esperar a f06. `CampaignProgress.ADDED_REWARDS` ficou vazio. Fonte da campanha
  (`tools/campaign_story_t380.py`) e `f01.tres` com `part: ""`.
- Preço/Destaque da Reika = PROPOSTA (faixa das lendárias do Daigo): mural 60.000/+46, traseira 30.000/+26, teto
  24.000/+20 (`docs/BALANCEAMENTO.md`). O caminhão da Reika NÃO foi montado (o Marco monta no editor de rivais).
- Bots e rivais aleatórios não usam (listas fixas em `TruckConfig`); protocolo de rede igual (33); só local (Campanha).


## 2026-11-14 · T-393 · Retratos sem fundo e convenção das vozes por personagem (pedido do Marco)
- **Retrato de personagem = PNG com transparência.** O fundo cinza em degradê das imagens da Meshy saiu de todas as
  imagens de personagem (7 chefes, Mecânico, 2 protagonistas; base + 5 expressões). Recorte LOCAL com numpy no Python do
  Blender (`blender/scripts/build_t393_semfundo.py` + `lib/t393_matte.py`), sem Pillow e sem gastar créditos da Meshy.
  Os originais não mudam: a versão sem fundo fica ao lado, `<nome>_semfundo.png`; no jogo, os 45 PNGs de
  `game/assets/ui/portraits/` foram trocados mantendo os nomes (os `.tres` não mudaram); backup em
  `docs/backup_retratos_2026-11/`. O cortador do jogo (`tools_dev/make_portraits_t366.gd`) passa a preferir o `_semfundo`
  (`--opaque` = como antes). Daigo (`rival1*`) já tinha alfa e não mudou.
- **Atrás do retrato vai uma "luz de estúdio"** (`PortraitBack`: gradiente radial em laca ou azul-noite, mais claro atrás
  da cabeça) nas caixas que mostravam o retrato direto sobre o painel: reação do chefe no resultado, conversa do mecânico
  na garagem, escolha do protagonista, ficha da fase (StageCard, agora com recorte quadrado do ROSTO) e lista do editor de
  rivais. O diálogo da campanha fica sem moldura (o personagem "em pé" sobre a tela escurecida) e a foto do chefe na
  Campanha/Fretes (`RivalPortrait`) já tinha o seigaiha vinho atrás.
- Regra do recorte (para refazer igual): fundo = liso, parecido com o fundo estimado E ligado à borda (de cima/lados no
  busto; também de baixo no corpo inteiro); o que não encosta no fundo é personagem (roupa preta sobre fundo escuro não
  vira buraco). Fundo escuro (< 55 de 255) desliga a "zona de fios" (o resto que sobra é cinza-escuro, invisível na
  interface escura). Ajustes por imagem na tabela `OPTS` do script (mecânico e terno).
- **Vozes:** convenção `docs/Personagens/<Nome - Apelido>/voz/<código>.mp3` (código do banco da T-375 ou id da fala do
  mecânico) + `tools/importar_vozes_personagem.py` (padrão = só mostra; `--aplicar` converte para OGG, grava em
  `game/assets/audio/voices/<voz>/`, liga ao personagem e ao rival, sem apagar a voz antiga). Destino proposto = a voz de
  chefe já reservada (`chefe_01`…`chefe_07`). **A confirmar com o Marco** (ver `docs/VOZES_POR_PERSONAGEM.md`): um arquivo
  por fala ou só amostra; voz `chefe_0N` ou nova; idioma.

## 2026-11-14 · T-390 · Modelos Meshy: convenções, pivôs e o que ficou de fora
**Decidido pelo Claude (confirmar).** Detalhes em `docs/INVENTARIO_MODELOS_2026-11.md`.
- **Eixos:** os modelos de arquivo usam frente -Z e Y para cima, como o Godot. O interior que olha para o motorista vem com a face em +Z (`"front": [0, 0, 1]` no `.json`).
- **Pivôs:** `base`, `back`, `back_base`, `top`, `center`, `rim` (conforme a peça; a tabela do inventário diz qual).
- **Emissão da Meshy:** descartada em todos os modelos (eram manchas sem sentido).
- **Cor:** gravada (bake) numa UV nova. Nunca reduzir com a UV da Meshy, que rasga a arte em cacos na redução.
- **Compressor:** reclassificado como prop de oficina (é compressor de garagem, não peça de caminhão).
- **Estante de metal (`Industrial_Metal_Shelf`):** ficou de fora. As prateleiras de grade viram lâminas na redução.

## 2026-11-14 · T-398 · Pinturas do caminhão do Takeshi Mori + LONA ESTAMPADA nas cargas lonadas (pedido do Marco)

- **Parte A (Takeshi Mori, `boss_veteran`)**: as 4 imagens JPEG de `docs/Personagens/Takeshi Mori - Gordinho/Pintura Caminhão/`
  viraram 3 peças no mesmo sistema da T-397: `wall_mori_tigre` (lado esquerdo = `esquerdo.jpeg`, vale dos templos com o
  Fuji; lado direito = `direito.jpeg`, tigre branco no penhasco), `wallrear_mori_tigre` (`atras.jpeg`, tigre na moldura de
  sakura) e `wallroof_mori_tigre` (`topo.jpeg`, em pé: o alto da imagem na frente). Nomes "Mori · Tigre branco e o vale
  dos templos (laterais)", "Mori · Tigre branco na moldura de sakura (traseira)", "Mori · Tigre branco entre as nuvens
  (teto)" (en "Mori · White tiger ..."). Sem espelho e sem recorte nosso: o mural e o teto usam a proporção da própria
  imagem (`mural_aspect` e o opcional novo `roof_own_aspect`). Grupo Wallpapers, **lendárias**, prêmio da 2ª vitória
  (f03 + revanche f07) pelo mecanismo da T-397 sem mudar nada nele (`reward_of = "boss_veteran"`, `reward_wins` padrão 2).
  Preço/Destaque = PROPOSTA (faixa lendária): mural 60.000/+46, traseira 30.000/+26, teto 24.000/+20 (subiram para 90.000/+52, 45.000/+30, 36.000/+24 em 2026-11-15, commit c4d72b3d).
- Ferramenta: `import_murais_t299.py` aceita a pasta `Pintura Caminhão` (sem o "do") além de `Pintura do caminhão`
  (`PERSON_PAINTS`); JPEG já era aceito. Texturas em `game/assets/vehicles/dekotora/paint_t398/`.
- **Parte B (pergunta do Marco: dá para customizar a lona?)**: **sim**, e ficou com cara de lona. Escolha do Claude
  (formato mais simples): **nas cargas lonadas as pinturas que já existem vão NA LONA**, sem peça nova nem ficha nova:
  - **Lona verde e graneleira**: Mural = os dois lados da lona (cada lado com a sua arte), Pintura da traseira = traseira
    da lona, Pintura do teto = teto da lona. Antes o mural era recusado nessas cargas ("a imagem vai nas Tampas"); as
    Tampas (T-283) continuam como estavam, independentes.
  - **Caçamba tapada**: Pintura do teto = em cima da lona preta. Precisa da "Lona da caçamba" instalada (motivo novo
    `reason.needs_dump_tarp`; comprar pode); tirar a lona tira o teto (fica guardado). Mural e traseira da caçamba
    continuam na chapa, como na T-283.
  - Lona sem pintura = a de fábrica (verde / preta). A ficha da pintura nessas cargas mostra "Nesta carga a pintura vai
    na lona ...".
  - Formato descartado: "Imagem da lona" na ficha (como as Tampas) pediria peça grátis nova, ação de rede nova e
    escolher 3 imagens numa ficha só; as fichas de pintura que já existem fazem o mesmo.
- **Como parece lona (TarpSkin + TarpMeasure, feito no jogo)**: uma "pele" 6 mm por fora da lona de fábrica, medida por
  raios só contra a malha da lona (uma vez por modelo, ~0,1 s no PC): segue as quinas arredondadas, as dobras e a barra
  irregular da graneleira. Cordas, arcos, cintas e ferragens continuam POR CIMA da estampa. Material de tecido: fosco
  (rugosidade 0,86, sem metal), brilho de borda leve, textura de detalhe de rugas e trama que repete (2 texturas 256×256
  feitas por `python -I tools/gen_tarp_fabric_t398.py`), cristas de 1 cm onde os arcos levantam a Lona verde com o vão um
  pouco mais escuro, barra dobrada com costura e ilhoses embaixo, costura nas quinas. A arte não é escurecida. À noite
  acende como os murais (MuralGlow, a mesma emissão da arte).
- Encaixe da arte na lona (mais comprida que o baú: 5:1 a 7:1 nos lados): estica até 1,2× e depois corta (centrado no
  rosto/foco da arte, até sobrar 45%), sem deformar o tigre.
- **Peso**: ETC2 das texturas do Takeshi + tecido conferido no teste (< 2,2 MB). Celular: até ~7 mil triângulos a mais
  com as 4 faces estampadas (a carga inteira tem ~55 mil), +1 chamada de desenho por face.
- **Bots não estampam a lona** (`TruckConfig.bot_part_ids` filtra; rivais do editor só se o Marco montar).
- **Rede**: protocolo continua 33 (só a regra de encaixe mudou; cliente e servidor da mesma versão concordam). Se houver
  servidor online antigo, ele não aceita pintura na lona: subir para 34 junto com o próximo APK (pendente com o
  coordenador; 3 testes fixam 33).

## 2026-11-14 · T-394 · A voz de cada chefe, as falas novas e o editor ouvindo
**Decidido pelo Marco (pedido da T-394):** cada chefe usa a voz que ele criou no ElevenLabs (amostra na pasta do
personagem): Daigo Tanaka = `Homem_Jovem_adulto_ch1`, Reika Nakamura = `Mulher_jovem_animada`, Takeshi Mori =
`Homem_Adulto_gord`, Ren Kurogane = `Homem_voz_energica_jovem`, Miyuki Kanzaki = `MUlher_voz_normal`, Renji Kuroda =
`Homem_Jovem_boa`, Daichi Shirogane = `Homem_voz_forte_centrada` (os 7 nomes batem com os arquivos). As vozes ficam em
`chefe_01`…`chefe_07` (status "escolhida" até chegar o áudio). Falas novas em japonês; o Marco cola o texto no
ElevenLabs e gera um arquivo por fala; solta em `docs/Personagens/<Nome - Apelido>/voz/<id>.mp3` e roda o importador.
**Decidido pelo Claude (confirmar):**
- **Falas por chefe:** 16 de base (2 entrada, 3 provocação, 1 acelerada, 2 ao ultrapassar, 2 ao ser ultrapassado,
  2 batida, 2 vitória, 2 derrota; a "acelerada" foi acrescentada para chegar às 16 pedidas) + 3 de revanche (Daigo,
  Takeshi, Reika Nakamura, Ren, Miyuki) ou 2 de último chefe (Renji e Daichi) = 131 falas. Fonte única:
  `tools/falas_chefes_t394.py` → `game/data/voices/chefe_0N/falas.tres` (`VoiceOwnLine`), `docs/AUDIO_VOZES.md`,
  `docs/audio_falas_chefes_t394.csv`, `docs/REVISAO_JAPONES.md` seção 4 (todas pendentes de nativo).
- **Na corrida o chefe fala só as falas dele** (`VoiceBank.candidates`); o perfil de 24 falas do banco fica de reserva.
  Abertura do duelo: 1º encontro = entrada; caminhão nível 2 (2º encontro, fases 6 a 10) = revanche; rival de nível único
  (fases 11 e 12) = último chefe (`RivalAppearance.duel_context`, `VoiceBank.opening_line`; vale também no "Testar
  abertura" do editor e no botão Voz da aba Fases).
- **Registro de fala:** Daigo kansai-ben (Homem de Naniwa); Reika Nakamura fala de Tóquio teatral (atashi); Takeshi fala de
  velho (washi, -ja); Ren gíria jovem; Miyuki kyō-kotoba leve (-dosu, -e, ōkini); Renji keigo de negócios (cai quando
  perde); Daichi fala de chefe yakuza (washi, -ja) **sem** marcar o dialeto de Hiroshima.
- **Quem é diferente de quem** medido nas amostras (`tools/analisar_amostras_vozes_t394.py`: altura, melodia, sílabas/s).
  Parecidas no original: Daigo × Ren e Takeshi × Daichi. O jogo separa com pós-processamento dentro de ±5% (Daigo altura
  0,96; Ren 1,04 e vel. 1,02; Takeshi 1,03 e 0,98; Daichi 0,95 e 0,93; Renji vel. 1,04; Miyuki vel. 0,97). Regra de
  "parecida": altura < 1,5 semitom, ritmo < 0,5 sílaba/s e melodia < 4 semitons (`VoiceCast.measured_close`).
- **Editor:** botão "Amostra da voz" (ficha do rival e Banco de vozes) toca o mp3 do ElevenLabs direto da pasta do
  personagem (só PC; não entra no jogo); lista das falas com a situação; "parecida no original" em cinza no Banco.
- **Rival de nível único** também na garagem do editor (só o botão N1, Ctrl+2 não abre nível 2), na tabela de comparar,
  no "copiar para o nível" e no teste rápido; o relatório conta 1 nível para eles ("8 de 20").
- **Não tocado:** `game/data/rivals/boss_kanto/rival.tres` (alteração do Marco em andamento): o Daigo ainda corre com
  `aniki_m40` até trocar a linha `voice` para `chefe_01` (o editor mostra o aviso "personagem e rival com vozes
  diferentes"). Imagens do Daigo não geradas (a sessão não tinha a Meshy): prompts em `docs/IMAGENS_DAIGO.md`.

## 2026-11-14 · T-391 · Interior da cabine como peças, POR DENTRO na garagem e mostradores do jogo

**Decidido pelo Claude (confirmar).** Detalhes técnicos na seção "Interior como peças (T-391)" de `.claude/skills/godot-dekotora/SKILL.md`.
- **6 peças em 5 encaixes**, fora da loja: `shop_hidden = true` + `unlock_flag = "interior_t391"`. A flag só liga pelo editor de rivais. Economia congelada: nenhuma delas se compra.
  - `int_seat` (Bancos, `int_seat_t390`).
  - `int_wheel` (Volante): `int_steer_t390` como opção extra; o `wheel_t348` continua o padrão.
  - `int_cluster` (Quadro de instrumentos): 2 opções, `int_cluster_digital_t390` e `int_cluster_hybrid_t390`.
  - `int_console` (Console central, `int_console_t390`).
  - `int_hang` (Rádio PX, `int_cb_radio_t390`), no teto.
- **Sem `accessory_id`**: não se montam por fora do caminhão; só aparecem dentro da cabine (`CockpitView`).
- **Interior de fábrica não muda**: com o encaixe vazio fica o interior da T-348 (`wheel_t348`, banco do kit, mostradores desenhados).
- **Garagem**: CÂMERA > POR DENTRO. Pode-se ver o caminhão com as peças de interior, sem precisar da corrida.
- **Corrida**: câmera de dentro da cabine da T-325 (tecla F), opcional e nunca a padrão. O volante gira e o painel mostra velocidade e marcha.
- **Mostradores**: os mostradores do jogo (velocidade e marcha) são desenhados num shader de 7 segmentos (`CockpitDisplay`).
- **Classes novas**: `InteriorParts`, `CockpitFit`, `CockpitParts`, `CockpitDisplay`, `GarageInterior`.
- **Teste**: `-- --only=interior_t391` (11/11). Ao varrer `data/parts`, pular `InteriorParts.is_interior(d)`, porque essas peças não têm `accessory_id`.

## 2026-11-14 · T-392 · Props de oficina e escritório (garagem e menu)

**Decidido pelo Claude (confirmar).** Detalhes técnicos na seção "Props de oficina (T-392)" de `.claude/skills/godot-dekotora/SKILL.md`.
- **Escritório da Campanha** é o terraço da mesa do mapa do menu.
- **Parede de ferramentas** fica solta, a oeste da plataforma da garagem.
- **Ventilador** fica parado (malha única, sem animação).
- **Relógio** tem mostrador novo, com números e a hora real do aparelho.
- **Mapa** usa o contorno do papel do modelo (Meshy `route_map`, só a moldura) com o nosso Japão por dentro. O mapa é clicável só no menu (abre a Campanha).
- **Estante** por código, com 4 prateleiras e a textura recortada da estante Meshy (que foi deixada de fora na T-390).

## 2026-11-14 · T-399 · Peças exclusivas dos 2 últimos chefes (lote 1, para o Marco aprovar o estilo)

**Decidido pelo Claude (confirmar).** Detalhes em `docs/CONFERENCIA_MARCO.md` (seção T-399) e na skill `godot-dekotora` ("Peças dos chefes (T-399)").
- **Daichi Shirogane** (`boss_oyabun`, yakuza): tema **"Ryūjin" (deus dragão)**, tirado do retrato (haori preto com dragões
  dourados e ondas, brasão de família, tatuagem vermelha): laca preta + ouro fixo (`paint_gold`) + vermelho laca + neon
  vermelho (cor de fábrica `preto_vermelho`). Dragão em quase todas as peças; o **complemento do teto** é a "Segunda parte
  do teto" (`roof_box`): baú de laca com o dragão de ouro enrolado por cima, crista acendendo em onda do rabo à cabeça.
- **Renji Kuroda** (`boss_suit`, homem de terno): **3 ideias** pensadas, sem repetir temas do catálogo (que tem japonês
  tradicional, neon/LED, anime, cromo liso, dragão e tigre):
  - **(A) Art déco noir / arranha-céu (ESCOLHIDA)**: o terno risca de giz vira caneluras cromadas, a era dos chefes de terno
    (anos 1930) vira degraus de arranha-céu, leques de raios (sunburst) e lâmpadas de letreiro brancas frias. Por quê:
    nenhuma peça do jogo é geométrica desse jeito; contrasta de propósito com o dragão orgânico do Daichi; formas de caixa
    e raios ficam nítidas no celular e baratas em triângulos; a peça épica sai natural (coroa de arranha-céu).
  - (B) Alta relojoaria / cronógrafo (o relógio de aço do retrato, a música "Kaeranu Kisetsu", tempo que não volta):
    calota-mostrador, engrenagens, ponteiro de luz girando no teto. Ficou de fora: rodas, grade e teto viram todos círculos
    parecidos, saias e escapamento não têm forma natural, e o ponteiro girando pediria uma animação nova no shader.
  - (C) Corvo negro (Kuro-da, karasu): penas de obsidiana, asas abertas no teto. Ficou de fora: asas lembram a asa dourada
    (retirada) e o aerofólio; curvas orgânicas competiriam com o dragão do Daichi.
- **Peça épica do Renji = o deque frontal** (`andon`): "Coroa do arranha-céu", família rara como os tetos da T-382 (sem 2º
  nível; nada vai junto em cima). As janelas acendem de baixo para cima até a agulha (`light_anim` "sequence"). Por isso o
  Renji não tem `roof_box` no lote 1 (com a coroa no teto ele não montaria).
- **Deque do Daichi aceita a segunda parte do teto em cima** (`stack` box): o baú do dragão vai POR CIMA dele (por baixo
  não: o dragão fica por cima). Conferido nas 7 cabines.
- **Regras iguais às da T-382**: fora da loja (`shop_hidden`), flag nova do editor de rivais `boss_parts_t399`
  (`PartUnlocks.EDITOR_FLAGS`), `rival_exclusive` = o chefe dono, sem preço, sem prêmio (os itens extras dos chefes foram
  adiados pelo Marco). Raridade **lendária** (regra do Marco para itens de chefe). **Destaque (Fama da peça) = proposta**
  gravada no `.tres` (conta no destaque do caminhão do chefe no editor); **preço proposto só no documento**.
- **Grade só da família japonesa** (chata, JAC, curta, Canter); HAYATE e americana ficam para o lote 2.
- **Neon de chão**: 2 desenhos novos feitos pelo jogo (`UnderglowFit` "uroko" e "deco"); os outros 4 não mudaram.

## 2026-11-14 · T-407 · 6 rodas novas da Meshy como peças fora da loja (lote 1 da Parte 4 do 23F)

**Decidido pelo Claude (confirmar).** Detalhes em `docs/CONFERENCIA_MARCO.md` (seção T-407) e em `docs/MESHY_CRIADOS.md`.
- **Fora da loja**: as 6 rodas (`wheel_chrome_spokes`, `wheel_deep_dish`, `wheel_star`, `wheel_turbine`, `wheel_neon`,
  `wheel_rusty_work`) são peças de roda com `shop_hidden` e flag `wheels_t407`, liberadas só no editor de rivais. Sem preço,
  sem Fama e sem forma de obter no jogo.
- **Raridade comum.**
- **Modelo da Meshy**: `meshy-6` nas rodas (a `meshy-6-lite` foi descartada: aço genérico, sem os raios pedidos).
- **LOD das peças de roda**: `model_lod` e `lod_m` = 12 m no catálogo (roda cheia até 12 m; dali até 60 m o LOD1). Na
  qualidade Baixa só o LOD1.
- **Material**: cromo e dourado do jogo; a luz neon `lamp_cyan` vai por máscara de código no anel da aba; a emissão que a
  Meshy gerou foi descartada.

## 2026-11-14 · T-409 · som do raio do duelo e TAM TAM TAM da chegada

**Decidido pelo Claude (confirmar).** Detalhes em `docs/CONFERENCIA_MARCO.md` (seção T-409) e em `docs/AUDIO_ELEVENLABS.md`.
- **Raio da abertura do duelo** = `duel_bolt_t409.wav` (o `duel_thunder` remixado: estalo, corpo e cauda curta). Opção
  "Reduzir clarões" = −4 dB.
- **Chegada** = `finish_slam_t409.wav` (TAM TAM TAM, 1,3 s) no corte lateral: 1ª batida com a câmera de lado (1,267 s depois
  da linha) e 3ª no fim do corte. Uma vez por corrida, barramento SFX.
- `duel_thunder.mp3`/`.wav` e `vs_taiko_hit` mantidos (os guardiões e a chuva seguem com `duel_thunder`).

## 2026-11-14 · T-404 / T-414 · som novo dos motores (ElevenLabs afinado pelo giro) como OPÇÃO, padrão igual

**Decidido pelo Claude (confirmar ao ouvir).** Detalhes e medidas em `docs/audio_t404/README.md` e na seção 12 de
`docs/AUDIO_ELEVENLABS.md`; para o Marco, `docs/CONFERENCIA_MARCO.md` (seção T-404 / T-414).
- **Padrão continua "loops"** (sintetizados da T-197/T-298) no PC e no celular. O som novo é o modo `el`, em
  Opções > Áudio > Som do motor > "Novo (ElevenLabs afinado)" e na cena de teste do motor.
- **Como**: 19 clipes de 10 s (1.900 créditos, `eleven_text_to_sound_v2`, sem o modelo Fable) afinados por
  `tools/el_engine_t404.py` → 40 loops `el_<i6|i6t|v8|i4>_<on|off>_<rpm>.ogg` (+1,09 MB no APK). Só os 10 loops ON/OFF
  de cada motor trocam; escapamentos (T-347), turbina, estalos, freio-motor e troca de marcha continuam por cima.
- **Reaproveitamento**: o "pé fora" do 6 cil. preparado e do leve usa o clipe do 6 cil. padrão (`i6_off_b`) com as
  ressonâncias 12% e 15% acima; os clipes próprios gerados para eles saíram ruins (medido: o do preparado, um zumbido de nota só; o do leve, só
  grave, nada acima de 250 Hz) e não foram usados. Por isso 3 dos 4 motores soltam o acelerador com o mesmo som de base.
- **Rivais**: no modo `el` os outros caminhões também tocam os loops novos no PC; no celular não (`el_rivals_mobile`
  falso até medir o custo lá).
- **Medido na T-414 (honesto, o Marco ainda não ouviu)**: emenda sem degrau (0,4 a 0,9 do maior passo normal, limite
  1,5), nível a menos de 0,3 dB dos sintetizados (mistura e escapamentos continuam equilibrados). Mas o ritmo das
  explosões é fraco: periodicidade no período das explosões, grave 0,5 a 0,7 (sintetizados 0,9; gravação real 0,9) e
  "batida" dos médios 0,05 a 0,14 (sintetizados 0,8; gravação real 0,2 a 0,3). O V8 acelerando é o pior (grave 0,18).
  O leve acelerando é o melhor (batida 0,55). Quer dizer: o som novo tem timbre mais "de gravação" e mais brilho, mas
  menos tec-tec de diesel e um tom menos preso ao giro.
- **Decisão pendente do Marco**: ouvir `docs/audio_t404/` e escolher entre manter como opção, virar padrão em algum
  motor, apagar os 40 loops (−1,09 MB) ou pedir a versão misturada (som novo por cima do ritmo dos sintetizados, sem
  gastar créditos).

## 2026-11-14 · T-416 · Peças da Meshy aprovadas: grade e baú do Daichi, banco/lustre/câmbio de interior (NEON E LUZ)

**Pedido do Marco: aprovou as peças da Meshy e exigiu "PRECISA TER NEON E LUZ OK". Detalhes técnicos decididos pelo Claude
(confirmar).** Conferência em `docs/CONFERENCIA_MARCO.md` (seção T-416).
- **Daichi (exclusivas, fora da loja, flag `boss_parts_t399`, lendárias, preço 0)**: `grille_ryujin_daichi` ("Grade da
  cabeça do dragão de ouro", a cabeça refinada da T-413 no meio da moldura de laca e ouro da T-399) e
  `roofbox_shrine_daichi` ("Baú do santuário do dragão", o santuário-pagode da T-413 sobre um baú de laca com 2 lanternas
  de pedra). **As antigas ficam** (`grille_ryu_daichi` "Grade da cara de dragão" e `roofbox_ryu_daichi` "Baú de teto do
  dragão") como alternativa: campo novo `PartDef.alt_of` (a nova aponta a antiga); o editor de rivais não avisa "duas
  exclusivas no mesmo encaixe" para esse par (`RivalExclusive`), mas continua avisando para qualquer outro par.
- **Luz e neon**: a emissão da Meshy virou MÁSCARA (nunca textura): olhos e brasas da cabeça = `lamp_tail` (acendem à
  noite sem piscar), lanternas do santuário = `lamp_ruby` animadas; neon de contorno = papel `deco_neon` (vermelho de
  fábrica, troca com a cor L/R), contorno de LED da grade = `deco_led`; o baú acende EM ONDA da esquerda para a direita
  (`light_anim` "wave", fase na UV.x, como o baú da T-399). O ouro da Meshy virou o ouro do jogo (`paint_gold`, matcap:
  brilha de dia e de noite); preto/vermelho/marfim ficam na textura (cor gravada + normal, sem metal).
- **LOD em peça comum (novo)**: `model_lod` + `lod_m` (15 m) no catálogo valem agora para qualquer peça montada por
  `AccessoryCatalog.attach` e para a peça de cima do deque (`TruckNode._mount_top`): LOD0 até 15 m, LOD1 até 90 m, só o
  LOD1 na qualidade Baixa (como as rodas da T-407). Triângulos: grade 9.270 (LOD1 3.934), baú 10.837 (LOD1 4.047);
  originais 1,36 e 1,49 milhão. Teto pedido (12 mil / 18 mil) respeitado; o LOD1 cabe no orçamento de uma peça (4.500).
- **Medidas**: cabeça achatada em relevo (9,4 cm de fundo, como a grade da T-399: mais funda sai da caixa do encaixe);
  baú com 0,65 m de altura total (mais alto não cabe em cima do deque nas cabines altas, `stack_max_y`). Grade embutida
  aceita até 5 cm no vão dos faróis, como as da loja e a da T-399 (`LEVE_OK`).
- **Texturas (ETC2)**: grade cor 512 + normal 256 (a cabeça é quase toda ouro do jogo, sem textura); baú cor 1024 +
  normal 512; LOD1 só cor 256.
- **Interior (LOJA, de todos)**: `int_seat_velvet_t416` (Bancos), `int_chandelier_t416` (Enfeite pendurado) e
  `int_shift_dragon_t416` (**encaixe novo "Câmbio"**, `int_shift`, na subcategoria INTERIOR). Preço/Destaque PROPOSTOS na
  faixa do interior da loja: banco 22.000/14, lustre 20.000/14, câmbio 14.000/10; incomum; peso 0 (como todo interior).
  Muda a decisão da T-391 só para estas 3 (as 6 da T-390 continuam fora da loja).
- **Material do interior = chaves do CockpitLook** (`.json` `"look_keys": true`; o modelo veio cinza): veludo roxo
  (`velvet_purple`), ouro, laca, metal; luzes `neon` (fita de LED rosa nos frisos do banco), `lantern` (lanterna do
  lustre, acesa também de dia), `crystal`, `eye_red` (olhos do dragão). Acendem mais à noite junto com o farol.
- **O lustre ilumina a cabine**: com ele instalado, a luz da cabine passa a ser âmbar, no centro da lanterna, com força
  0,55 (a de fábrica é 0,10), e o lustre balança como o da T-234. Fica 16 cm atrás do retrovisor interno e acima dos
  olhos; o rádio PX de fábrica continua. O câmbio fica no alto da alavanca, virado para o motorista; a mão esquerda
  pousa em cima dele.
- **Peso no APK** (ETC2 + cenas importadas + miniaturas): 2,9 MB para as 5 peças (limite do teste 3,2 MB).

## 2026-11-14 · T-418 · som do motor 'el' como padrão (PC e celular)

**Pedido do Marco: "o som novo ficou bom".** O som do motor `el` (ElevenLabs afinado pelo giro, T-404) passa a ser o
**padrão no PC e no celular**. 'loops' continua em Opções como "Loops sintetizados (antigo)". Saves com Som do motor =
Padrão passam ao novo. V8 acelerando refeito com o clipe `v8_on_c` (periodicidade grave 0,23 → 0,75), 240 créditos,
saldo 26.358 (reserva de 15.000 das vozes intacta). Testes que precisam dos sintetizados fixam `mode_override = "loops"`.
Conferência em `docs/CONFERENCIA_MARCO.md` (seção T-418).

## 2026-11-14 · T-419 · peças da Meshy do lote 2 no jogo (bull-bar, samurai, escamas e grade de neon)

**Pedido: encaixar as 4 peças de carroceria da Meshy do lote 2 (T-415).** Decisões tomadas na execução:

- **Quem é loja e quem é exclusiva**: o bull-bar cromado com LED âmbar (`fb_bullbar_led`) vai para a LOJA, em todas as
  cabines, raridade incomum. O para-choque samurai (`fb_samurai_daichi`), o traseiro de escamas (`rb_uroko_daichi`) e a
  grade de neon azul do Renji (`grille_neon_renji`) são EXCLUSIVAS (flag `boss_parts_t399`, lendárias, preço 0), fora da
  loja. As antigas (`fb_ryu_daichi`, `rb_ryu_daichi`, `grille_deco_renji`) ficam como alternativa (`alt_of`).
- **Materiais por cor do triângulo, sem bake**: a malha e o UV da Meshy ficam como estão. Cada triângulo recebe um
  material pela cor da imagem (cromo, ouro, luz âmbar, lanterna, neon). A luz só acende quando pelo menos 70% das
  amostras do triângulo são da cor: um triângulo grande com a lanterna pintada num canto acendia inteiro pela média.
- **Para-choques da frente cortados em faixas TOP/MID/BOT**, ao longo de x (dense_x). O juiz de encosto
  (`StripFit.problems`) mede pelos VÉRTICES; uma caixa de 8 vértices só encostava nas pontas. A faixa MID estica de
  0,35 m (nas chatas largas) a 0,82 m (na chata).
- **Bull-bar sem abas laterais**: as abas entrariam na porta. Ganhou barra e painel de fixação. A versão com abas
  (BumperWrap) dá mais trabalho e fica como opção, a decidir pelo Marco.
- **LOD1 dos para-choques da frente separado no FrameFit**: o FrameFit "bumper" estica o LOD1 do catálogo (`part_lod1`)
  igual ao LOD0 e o deixa separado (`AccessoryCatalog.set_lod_ranges`). Sem isso o LOD1 ficava fora do merge.
- **HAYATE**: a caixa do encaixe recua junto com o `part_snap`. Na HAYATE o ponto e a caixa têm o mesmo erro da placa
  de fábrica, então a caixa vai junto.
- **Preço do bull-bar = PROPOSTA** (32.000 ¥, Destaque 20, fama mínima 20): ver `docs/BALANCEAMENTO.md` (T-419) e a
  decisão em `docs/CONFERENCIA_MARCO.md` (T-419).

## 2026-11-15 · T-410 · HUD, pausa e resultados com a identidade do menu

**Decisão:** o HUD da corrida, a pausa e a tela de resultados usam a mesma identidade do menu. Reaproveitam as fontes (Saira e Barlow), as cores e as molduras do kit, com detalhes da cultura Dekotora além de texto: andon, ondas, faixa de aviso, parafusos de latão e LED. Tudo é desenhado por código, sem shader. No perfil baixo sobram só retângulos. O texto "Pé na tábua!" mantém a exclamação (decisão do Marco).

Motivo: pedido do Marco (2026-11-14). Detalhes em `docs/STATUS.md` (seção "Pós-T-405 a T-421").

## 2026-11-15 · T-421 · sons da largada, chegada e assinatura (escolhas do Marco)

**Decisão do Marco:** largada A, chegada B (3,0 s, pico de −2,4 dBFS mantido, `FinishSlam.HIT_S` = 1,26) e assinatura B (OGG estéreo 192 kbps).

- T-444 (2026-11-17): a assinatura B é a abertura do jogo: toca uma vez no 1º menu inicial da sessão (barramento Music, volume de Música), depois entra `menu_citypop`; voltar ao menu vai direto à música do menu; `-- --no-signature` pula; `-- --play-signature` continua para ouvir na corrida.
- **O raio do duelo não faz som, só o trovão:** `duel_bolt_thunder.wav` (ElevenLabs, estalo em 3 ms + ronco) substitui `duel_thunder` na queda do raio. Motivo: `duel_thunder` abria com 0,5 s de chiado e zumbido de 200 Hz. `duel_thunder` continua para guardiões e chuva.
- `BOLT_T409` desligado. Os arquivos da T-409 ficam de reserva, sem uso.
- Candidatos do trovão em `docs/audio_t414/trovao/`. Conferência em `docs/CONFERENCIA_MARCO.md`.

## 2026-11-15 · Marco aprova as Meshy dos lotes 2 a 4 e as peças externas ("tudo entra")

- Lotes 2, 3 e 4 da Meshy e as peças externas aprovados: "tudo entra" (virou T-423 para encaixar as peças externas na oficina).
- O neon da moldura só nos itens raros "de momento".
- Parede de ferramentas: deixar como está (opção a).
- Preços e voz do `boss_kanto` e os murais do Dragão de Naniwa foram alterados a pedido do Marco; ok.

## 2026-11-15 · T-420 · modelos da Meshy por smart topology e refino

- Modelos por prévia smart topology `meshy-t2.5` (5 créditos) + refino `meshy-6` PBR (10 créditos), sem bake.
- Placas: face lisa repintada (o texto vem do Godot), ficam em branco.
- Metal da Meshy vira o material `chrome`.
- Escala por eixo quando a proporção veio errada.
- Os 29 modelos ficam em `game/assets/props/meshy_t420/{signs,truck,stage}`, todos com LOD1. Ainda não estão nas fases.

## 2026-11-15 · T-421 · peças exclusivas dos chefes (Daichi e Renji) feitas na Meshy

**Decisão (feita pela equipe, a confirmar pelo Marco):** 12 peças exclusivas dos chefes entram no jogo. Daichi: 5 peças. Renji: 7 peças. Todas sem preço (são recompensa de chefe).

- **Topos viram Deque frontal (slot `andon`, altura 1,24 m).** O torii do Daichi (`deck_torii_daichi`) e o leque do Renji (`deck_fan_renji`) entram como alternativas de `deck_oyabun_daichi` e `deck_crown_renji`. Com o torii, o Daichi fica **sem baú em cima** (revisto na T-424: aceitam o baú).
- **Encaixe Foguete:** a barra esticável (`rocket_ryu_daichi`, `rocket_deco_renji`) é a peça âncora. O foguete de verdade (`rocket_ryu_missile_daichi`, `rocket_deco_ship_renji`) é a alternativa e fica só na ponta da frente da faixa.
- **Viseira óculos** (`visor_ryu_megane_daichi`, `visor_deco_specs_renji`): altura de 0,18 m e hastes achatadas. Tem uma régua preta nas costas das viseiras para encostar na testa do motorista.
- **Traseiro do Renji** (`rb_deco_sky_renji`): tem `lamp_tail` (lanterna traseira) embaixo das colunas ciano.

Motivo: pedido do Marco (2026-11-15), commits 748594bf, dfd2e2cd, 8ec144e3, 7c0265a1 e fb41143d. Detalhes em `docs/STATUS.md` e `docs/CONFERENCIA_MARCO.md` (T-421). Dados em `docs/BALANCEAMENTO.md` (T-421).

## 2026-11-15 T-423 · peças externas da Meshy na loja (incomuns)

**Decisão:** com o OK do Marco ("tudo entra"), aro, escapamento, grade e para-choque da T-390 viram peças da loja, raridade incomum. Preço e Destaque são **PROPOSTA** na faixa incomum do mesmo encaixe (economia congelada): aro 24.000 ¥ / Destaque 16 / 48 kg / durabilidade 70; chaminé 30.000 ¥ / 20 / 90 kg / 60; grade 22.000 ¥ / 16 / 60 kg / 50; para-choque 29.000 ¥ / 18 / 300 kg / 190.

- A grade só vale nas cabines japonesas.
- A chaminé não tem LOD1, e a proteção furada é textura clara (em cromo os furos sumiam).
- As 4 ficam em ALL_CABS no `part_overlap`; chaminé e grade em LEVE_OK (até 5 cm).

Motivo: pedido do Marco (2026-11-15). Detalhes em `docs/STATUS.md` (seção "T-423") e `docs/CONFERENCIA_MARCO.md` (T-423). Dados em `docs/BALANCEAMENTO.md` (T-423).

## 2026-11-15 · T-424 · torii e leque aceitam o baú (decisão do Marco: "aceita baú sim")

**Decisão:** o torii do Daichi e o leque do Renji passam a aceitar o baú (2ª parte do teto), como o resto dos topos.

- O baú fica no teto e o topo vai em cima dele. O jogo escolhe a posição "POR BAIXO" sozinho.
- O topo encolhe por igual (0,45 a 0,75) até caber na altura máxima do teto, centrado no baú. Sozinho, continua com 1,24 m.
- Baú do dragão e do santuário não têm tampa plana, então o estrado ganha 4 pés (dourados no torii, cromados no leque).
- A Coroa do Renji continua sem aceitar baú.
- Viseiras de óculos: mantidas (decisão do Marco).

Motivo: pedido do Marco (2026-11-15). Detalhes em `docs/STATUS.md` (seção "T-421", pós-T-424) e `docs/CONFERENCIA_MARCO.md` (T-424).

## 2026-11-15 · T-408 · remodelagem: regras de modelagem e de build

1. `mesh3d.cylinder` limita o chanfro a 45% da face do lado (chanfro largo dobrava os triângulos da tampa).
2. Regra de modelagem: peças empilhadas ou encostadas ficam 2 mm para dentro (fundo, pontas, costas), nunca no mesmo plano de outra peça de material diferente.
3. Buzina com viseira embaixo sobe até apoiar nela (máx. 10 cm, 4 mm de folga), sem pedestal.
4. `catalog.json` não é regravado pelos builds de peça avulsa: copiar antes e restaurar depois (`build_t211_parts --only` DUPLICA peças da T-211).
5. Peças dos chefes da T-399 usam o mesmo `plate_box` e só recebem o conserto quando forem regeradas.

Motivo: pedido do Marco (2026-11-14, remodelagem autorizada). Detalhes em `docs/STATUS.md` (seção "T-408") e `docs/CONFERENCIA_MARCO.md` (T-408). Números em `docs/AUDITORIA_PECAS.md` (seção 15).

## 2026-11-15 · T-425 · foguetes da Meshy com o comprimento da caçamba

**Decidido pelo Claude (confirmar).** Pedido do Marco: "o foguete está pequeno, deveria ser do tamanho da caçamba".

- Foguete da Meshy em 3 módulos: HEAD = aletas (cauda); MID = trecho do corpo, espelhado e esticado 2x, repetido pelo jogo; TAIL = bico/cabeça de dragão.
- Neon do meio do Daichi refeito como linha limpa.
- Pior caso (2 lados, 10,6 m): LOD0 ~15 mil e LOD1 ~6,8 mil triângulos.
- Alternativa pendente: esticar o meio 3x (~12,5 mil triângulos, escamas mais alongadas). Marco decide.

Motivo: pedido do Marco (2026-11-15), commit 0bd7fff4. Detalhes em `docs/STATUS.md` (seção "T-421", pós-T-425) e `docs/CONFERENCIA_MARCO.md` (T-425).

## T-426 (2026-11-15)

Marco escolheu `trovao_2_boom_sem_crack` para o raio do duelo (so trovao, sem som estranho). Primeiros 0,20 s aparados em cruzamento por zero; gatilho do `duel_intro.gd` inalterado. Candidato 1 de reserva.

## 2026-11-15 · T-428 · escapamento alto × caçamba (T-408 3a/3b)

- (1) o protetor perfurado do escapamento de fábrica da caçamba (tubo, 2 anéis, ponta) some quando há escapamento alto naquele ponto, como espelho/para-lama/para-choque de fábrica; sem peça fica;
- (2) aceitos como estão (opção c): stack_j_amber na caçamba com americana (6,8 cm), stack_ryu_daichi e stack_deco_renji na caçamba com chata/americana/HAYATE (8–9 cm no tubo de fábrica);
- (3) para-choque traseiro no tanque cruza 2 mm: aceito.

Motivo: resposta do Marco "b e c ok, pode seguir".

## T-427 (2026-11-15): objetos da Meshy nas fases (placas e objetos da T-420)

- (a) Objetos da Meshy só atrás da mureta (≥ 13,6 m), na mureta (placas do viaduto) ou no espaço morto do pedágio.
- (b) Montagem depois de todo o cenário, varrendo o que existe: vegetação no caminho é escondida (clareira); qualquer outra coisa recusa o lugar.
- (c) Plano fixo por rota (`MeshyPropThemes.PLANS`) + semente pelo id da rota.
- (d) Cidade: nada no chão (9 m abaixo do viaduto).
- (e) Qualidade: baixa só no nível 0 e corte 30% antes; média até o nível 1; alta tudo e corte 25% depois. LOD1 a partir de 55 m (35 m na baixa).
- (f) Textos das placas pelo Godot (atlas + Label3D japonês com contorno). Pôster do outdoor = arte dos outdoors existentes.
- (g) Exportação: excluído só `assets/props/meshy_t420/truck/*`.

## 2026-11-15 · T-429 · degraus como peças da oficina (decisão 5 da T-408)

- Os 5 degraus clássicos (kw_steps, kw_steps_led, step_lit_dx, step_metal, step_metal_led) viraram peças da oficina com o mesmo id, preço, peso, durabilidade e destaque; só o modelo mudou.
- Encaixe embaixo da porta, atrás da roda da frente (na frente dela na JAC), simétrico.
- JSONs atualizados só nos degraus (`--steps-only`), porque o build completo mudaria o contorno de LED de vários caminhões.

## 2026-11-16 · T-430 · foguetes da Meshy com a seção dos foguetes da oficina

**Decidido pelo Claude (confirmar).** Pedido do Marco: "do tamanho dos outros, seguir padrão".

- Corpo de 0,15 m nominal (0,248 m no jogo, igual ao Foguete redondo), com escala uniforme.
- Trecho do corpo igualado à seção dos outros foguetes.
- Aletas encolhidas por eixo, só fora do corpo.
- Trecho do meio reduzido sem anéis presos (o corte vem depois).
- Barras sem mudança.

Motivo: pedido do Marco ("do tamanho dos outros, seguir padrão"), commit ba63748b. Detalhes em `docs/STATUS.md` (seção "T-421", T-430) e `docs/CONFERENCIA_MARCO.md` (T-430).

## 2026-11-16 · Decisões do Marco na conferência (T-421, T-427, T-429, T-430)

- **T-430**: o corpo do foguete do Renji fica cromado como está (o Marco não escolheu as alternativas: cor sem metal ou preto).
- **T-429**: degraus aprovados (os 5 como peças da oficina, com o encaixe medido).
- **T-421**: viseiras óculos baixas e rasas e os topos do Deque frontal (que tiram o baú do Daichi, com o torii) ficam como estão por enquanto. O Marco reavalia depois.
- **T-427**: aprovado. Os 3 pontos opcionais foram aceitos: cidade só com placas na mureta e cabines do pedágio; clareiras tirando algumas árvores; textos 工事中, 渋滞注意, 合流注意, 霧 注意 e この先 渋滞 / 2km.
- **APK**: só depois de finalizar todos os ajustes (nada de APK antes disso).
- **Sons**: o Marco ouve depois (não há revisão de som nesta rodada).

Registrado pelo coordenador (T-431). Conferência: `docs/CONFERENCIA_MARCO.md` (seções T-421, T-427, T-429 e T-430).

## 2026-11-16 · T-432 · Economia parte 1: levantamento, simulador e proposta (PROPOSTA, PENDENTE DO MARCO)

- **Nada mudou no jogo** além da correção abaixo. Números de hoje: `docs/ECONOMIA_ATUAL.md`. Proposta: `docs/ECONOMIA.md`.
  Simulador: `docs/economia/` (`python -I docs/economia/simulador.py`).
- **Bug do pagamento 66.520 ¥ (resolvido)**: o print era do resultado de demonstração (`--demo=result`) com o total e o bônus
  de posição escritos à mão (9.600 = bônus do 2º lugar numa vitória). A conta certa da demonstração é
  48.000 − 2.880 + 24.000 + 5.900 (Fama) = **75.020 ¥**. Os campos de dinheiro escritos à mão saíram de
  `game/scripts/ui/result_demo.gd`; teste `game/tests/test_pay_t432.gd` (tela = linhas = saldo; prêmio da fase à parte).
- **Diagnóstico**: hoje o jogador casual (30 min/dia) completa o caminhão (melhor peça dos 33 encaixes + V8 + turbo duplo)
  em **6,5 dias / 3,9 h**; o intenso (3 h/dia) no 1º dia (1,6 h). Uma vitória média vale ~140.000 ¥ e uma lendária custa
  ~60.000; a Fama da corrida é o Destaque inteiro (não trava nada); o reparo come ~55.000 ¥ por corrida porque as peças
  laterais quebram em quase todo duelo (medido no Godot, `game/tools_dev/measure_economy_t432.gd`).
- **PROPOSTA (não aprovada)**: frete ×0,3; 1º lugar +20%; Fama ×20 ¥; derrota no prazo paga 25%; 4 primeiras vitórias do dia
  ×1,75; −25% por frete repetido no mesmo trecho no dia (piso 25%); nível do caminhão +6%/nível (Destaque ÷ 40, até +30%);
  prêmio das fases ×0,5; combustível (tanque 6, 1 por hora, corrida rápida grátis a 1.500 ¥); reparo grátis com espera
  (30 min a 4 h por raridade) ou pago ×0,3; reparo de estrada grátis até 60%; preços ×2 / ×4,5 / ×8 / ×11
  (comum / incomum / rara / lendária), mecânica ×4, modelos ×3; dinheiro inicial 20.000; Fama da vitória 6–12 + 10% do
  Destaque; Destaque mínimo por fase da Campanha (campo novo). Resultado: casual 58 dias (31 h), regular 43, intenso 26.
- Anúncio, gemas e dinheiro de verdade: **só ganchos** (fonte `wait` / `yen` / `ad` / `gems`), nada ligado.
- Perguntas abertas: seção 8 do `docs/ECONOMIA.md`.

## 2026-11-16 · T-439 · Conta, login e loja (PROPOSTA, PENDENTE DO MARCO)

- **Nada mudou no jogo.** Plano completo em `docs/CONTA_LOJA.md` (perguntas na seção j).
- Proposta de login: convidado automático (segredo do aparelho) + Google no Android ("Sign in with Google" pelo
  Credential Manager; plano B: Play Games Services) + "vincular com o celular" (código de 6 letras) no PC. Sem senha própria.
  O código de jogador deixa de abrir o perfil e vira só código de amigo; sessão de 30 dias; ENet com DTLS.
- Proposta de primeira abertura: nome (pode repetir, com #número) → personagem (picker da T-369) → cabine (5 grátis;
  americana com cadeado) → caminhão (baú pequeno fixo) → cores → resumo → fase 1.
- Proposta de item pago: **cabine americana** (só visual; cabine não entra na simulação). O baú pequeno é o primeiro
  caminhão e é grátis (carroceria tem capacidade/massa = progresso, nunca vendida por dinheiro real). Antes de vender:
  licença do modelo Kenworth (T-115), "trade dress" e auditoria de encaixe da americana.
- Grátis × pago: dinheiro real só compra aparência (cabine americana, pinturas especiais, peles de mural sem Destaque,
  luzes, buzinas, vozes, adesivos) e atalho de espera (gemas, com teto diário); passe só de aparência; VIP sem bônus de ¥/Fama;
  nunca caixa-surpresa (ECA Digital). Cabines novas da Meshy para vender: esperar as vendas da americana.
- Compra: Google Play Billing → servidor valida o recibo na Google Play Developer API → grava compra + direito (tabelas
  `purchases` e `entitlements`) → reconhece → libera. Estorno pela consulta de compras anuladas a cada 6 h. PC não vende
  por enquanto (usa os direitos da conta).
- Servidor proposto: opção A (servidor Godot + SQLite via addon `godot-sqlite`), migrável para Python + PostgreSQL
  (opção B, muda a stack: decisão do Marco) quando vier a assinatura VIP.
- Pré-requisitos de segurança antes de vender: `ProfileStore.sync_from_client` deixa de adotar o perfil inteiro do cliente;
  o servidor ignora `Settings.dev_unlock`; `_sanitize_loadout` só aceita cabine paga com direito ativo.

## 2026-11-17 · T-445 · carregamentos (decisão técnica)

- `load_threaded_request` sempre SEM sub-threads (3º argumento `false`) no jogo; com sub-threads, um `load()` da thread principal espera a leitura inteira (Campanha 15 s).

## 2026-11-17 · T-454 · servidor no modo conta (Supabase), etapa E2 parte 1

- **Interruptor `--account=on`, DESLIGADO por padrão.** Desligado, o servidor faz exatamente o que fazia (código de
  jogador + perfis JSON; `tools/net_test.sh` passou igual). Ligado: login por token do Supabase, perfil só do banco (P64),
  `dev_unlock` forçado a falso, save gravado com `srv_put_save` (comparar e trocar pelo `rev`).
- **Verificação do token local por JWKS (ES256).** O projeto assina com ES256 (chave P-256 publicada em
  `/auth/v1/.well-known/jwks.json`, sem chave de API) e o `Crypto` do Godot 4.7.2 confere ECDSA P-256 (conferido em teste).
  Não é preciso trocar a chave do projeto para RS256. Plano B pronto: `--account-verify=remote` (`GET /auth/v1/user`).
  Recusa `alg` diferente da chave (inclusive `none` e HS256), token sem `exp`, `aud` diferente de `authenticated`, `iss` de
  outro projeto, `role` diferente de `authenticated` e `sub` que não seja UUID. Tolerância de relógio: 10 s.
- **Segredos só em variáveis de ambiente** do servidor (`SUPABASE_URL`, `SUPABASE_SECRET_KEY`, opcional `SUPABASE_PUBLISHABLE_KEY`).
  O console nunca mostra a chave. A chave `sb_secret_` vai só no cabeçalho `apikey`; a antiga `service_role` (JWT) também vai como Bearer.
- **Leitura do save:** o `srv_get_account` devolve só o `rev`, então o servidor lê `player_saves` direto pela REST com a chave
  secreta (o `service_role` tem permissão). Assim não foi preciso mudar o SQL aplicado.
- **Protocolo continua 35:** o token entra como 5º argumento OPCIONAL do `c_hello`, e a conta como 4º argumento OPCIONAL do
  `s_welcome` (valor padrão ""). Assim, APK 35 e servidor sem o modo conta seguem compatíveis e não é preciso gerar outro APK.
- Conta nova (sem save): o servidor cria o perfil novo dele (nunca o do cliente), usa o **código de amigo** do banco como
  `player_code` e grava o 1º save (rev 0 → 1). Save de versão mais nova ou quebrado: login recusado (não sobrescreve).
- Conta `banned`/`merged`: recusada. `deletion_pending`: entra (pode cancelar a exclusão).
- `rev_conflict` (outro servidor gravou no meio): este servidor para de gravar aquele save até o próximo login e avisa no console.
- Teste de ponta a ponta sem internet: `ACCOUNT=1 bash tools/net_test.sh` sobe um Supabase FALSO local (`tools/fake_supabase_t454.py`)
  e tokens assinados por chaves de teste descartáveis (`game/tests/fixtures/jwt_test_*`, sem relação com o projeto real).

## 2026-11-17 · T-458 · Pinturas dos caminhões da Miyuki Kanzaki, do Ren Kurogane e do Renji Kuroda (pedido do Marco)

- As 4 imagens de cada chefe (`docs/Personagens/<chefe>/Pintura_caminhao` ou `pintura_Caminhão`) viraram 3 peças cada, no
  mesmo sistema da T-397/T-398 (grupo Wallpapers, lendárias, sem espelho e sem recorte nosso; nome começa pelo sobrenome):
  - Miyuki Kanzaki (`boss_geisha`, f05 + revanche f10): `wall_kanzaki_gueixa`, `wallrear_kanzaki_princesa`, `wallroof_kanzaki_jardim`.
  - Ren Kurogane (`boss_drift`, f04 + revanche f09): `wall_kurogane_fenix`, `wallrear_kurogane_fenix`, `wallroof_kurogane_fenix`.
  - Renji Kuroda (`boss_suit`, f11, 1 vitória): `wall_kuroda_dragao`, `wallrear_kuroda_dragao`, `wallroof_kuroda_escamas`.
- Cada pasta já vinha com 2 imagens 3:1 (laterais), 1 de 1,2:1 (traseira) e 1 de 1:3 (teto): **nenhuma sobra**.
- **Qual imagem vai em qual lado (escolha do Claude, os nomes dos arquivos não dizem):** a regra dos murais, cabeça/rosto
  para a FRENTE do caminhão (no lado esquerdo a frente é a esquerda da imagem). Fênix e dragão: a cabeça a esquerda vai no
  lado esquerdo. Miyuki: "Elegância..." (kanji 美 a esquerda) no esquerdo e "Gueixa sob Cerejeiras Douradas" (kanji 雅 a
  direita) no direito: o kanji fica na frente nos dois lados. Trocar é uma linha em `lib/t299_murais.py` (pergunta na
  conferência).
- **Valores**: os ATUAIS das pinturas de chefe (Daigo, Reika Nakamura, Takeshi Mori, desde o commit c4d72b3d de
  2026-11-15): mural ¥90.000 / +52, traseira ¥45.000 / +30, teto ¥36.000 / +24 (o pedido citava 60.000/30.000/24.000,
  valores antigos). A tabela `lib/t299_murais.py` passou a ter esses valores também nas peças da T-337/T-397/T-398 (antes,
  rodar a ferramenta voltaria os .tres aos valores antigos).
- Peso: ETC2 +5,04 MB (1,68 MB por chefe). Protocolo de rede não mudou (continua 35).

## 2026-11-17 · T-458 aprovada pelo Marco (pinturas de Miyuki, Ren e Renji)
- **Preços**: ficam os valores do código: mural ¥90.000 / +52, traseira ¥45.000 / +30, teto ¥36.000 / +24.
- **Miyuki**: 美 no lado esquerdo e 雅 no direito, aprovado.
- **Renji**: teto só com escamas, sem frente nem traseira, aprovado.
- **Google nativo (T-459)**: `--account=on` no servidor dos amigos só liga depois que o teste do login nativo passar no celular.

## 2026-11-18 · T-473 · tela de carregamento (pedido do Marco: "loading bonito e moderno")
- **Uma porta só**: toda troca de cena continua em `SceneFader.go(...)` (as ~30 chamadas não mudaram); a abertura do jogo
  (`main.gd`) também passou por ele. A tela é a cena `scenes/ui/TelaCarregamento.tscn` (`LoadingScreen`), criada pelo fader.
- **Quando aparece**: só se a troca passar de 0,3 s (`LoadPlan.SHOW_AFTER_S`); antes disso fica só o escurecer de sempre.
  Depois de aparecer, fica no mínimo 0,6 s (`MIN_SHOWN_S`) e mostra "Pronto" por 0,15 s. A corrida (cena pesada) mostra a
  tela já antes de montar, porque a montagem sempre passa de 0,3 s (antes ficavam ~1,4 s de preto no PC).
- **% real**: leitura em segundo plano da cena + do retrato do rival por `LoadJob` (status e progresso de
  `load_threaded_get_status`, sem sub-threads, T-445) e a montagem informada pela própria cena (`SceneFader.progress`: a
  corrida já informava; o menu passou a informar 2 pontos). Divisão da barra por cena em `LoadPlan.read_share` (corrida
  25% leitura / 75% montagem; menu 35/65; garagem 65/35; outras 90/10), medida no PC.
- **Durante a montagem** (um `_ready` longo, nada roda): a tela só muda `modulate`/`position` (LEDs são ColorRects, o %
  é um odômetro de colunas de dígitos, as dicas e frases já nascem prontas com alpha 0) e é desenhada por
  `RenderingServer.force_draw` a cada 200 ms; se já existe uma câmera 3D, o 3D é desligado só nesse quadro forçado.
- **Leve**: nenhuma imagem nova (caminhão neon e brilhos por código; seigaiha = shader do menu); durante a leitura o 3D da
  cena antiga fica desligado atrás da cortina opaca (`disable_3d`), o que deixou a leitura da garagem ~0,5 s mais rápida.
- **Fontes**: o pedido citava Dela Gothic One / Chakra Petch, mas o kit (DIRECAO_UI) usa Saira ExtraCondensed, Barlow
  Semi Condensed e Share Tech Mono; ficou o kit (nenhuma fonte nova no APK).
- **Erro**: cena que não carrega mostra "Não deu para carregar. Voltando." e o jogo fica onde estava (nunca trava).
- Textos: `loading.*` em pt-BR e en (30 dicas sobre controles, garagem, fretes, dano, chefes e vozes); as dicas seguem os
  termos fixos (pedir passagem, embalo, online).

## 2026-11-18 · T-477 · Pinturas do caminhão do Daichi Shirogane (pedido do Marco)

- As 4 imagens de `docs/Personagens/Daichi Shirogane - Yakuza/Pintura Caminha` viraram 3 peças no mesmo sistema da
  T-458 (grupo Wallpapers, lendárias, sem espelho e sem recorte nosso; nome começa pelo sobrenome "Shirogane ·"):
  `wall_shirogane_samurai` (mural, um desenho por lado), `wallrear_shirogane_oni` (traseira), `wallroof_shirogane_sangue`
  (teto, em pé). `reward_of = boss_oyabun`: o Daichi tem um encontro só (f12, `reward_wins = 1`), então vêm de graça na
  1ª vitória contra ele. Nenhuma imagem sobrou (2 de 3:1, 1 de 1,2:1, 1 de 1:3).
- **Qual imagem vai em qual lado (escolha do Claude, os nomes não dizem):** regra dos murais, cabeça/olhar para a FRENTE
  do caminhão. "Samurai Oni sob a Lua Cheia" (kanji 鬼神 à esquerda, samurai e espada virados para a esquerda) = lado
  esquerdo; "Samurai Oni Sob o Kanji Dourado" (修羅 à direita, samurai para a direita) = lado direito. Nos dois lados o
  kanji e o olhar ficam na frente. Trocar = uma linha em `lib/t299_murais.py`.
- **Valores**: o padrão das pinturas de chefe já aprovado (mural ¥90.000 / +52, traseira ¥45.000 / +30, teto ¥36.000 /
  +24). Nada novo na economia.
- Peso: ETC2 +1,68 MB. As pinturas não mudam o protocolo de rede (peça viaja pelo id, sem massa, fora dos bots).

## 2026-11-18 · T-461 · Vozes no celular, escolha da voz do jogador

- **Diálogos da Campanha falam com a voz do chefe**: cada fala do rival nos diálogos (antes/depois da fase e reação no
  resultado) toca uma fala PRÓPRIA do chefe (as 18-19 gravadas na T-394), escolhida pelo momento: abertura/provocação
  antes da fase (revanche = `rematch_`, chefes finais = `final_`), derrota (`hit_`/`lose_`) quando o jogador ganha,
  vitória/provocação quando o chefe ganha. Agora TODAS as 110 falas do rival têm voz (antes metade não tinha id). A
  legenda continua sendo o texto do diálogo; o áudio é uma frase japonesa do mesmo clima (não é tradução literal).
  Gravado nos dados (`data/campaign/fNN.tres`, campo `voice`) por `tools_dev/fill_campaign_voices_t461.gd`; quem
  rodar de novo `tools/gen_t313_campaign.py` precisa rodar a ferramenta T-461 depois (o teste acusa).
- **Só voz com áudio completo** entra na lista do jogador e no sorteio dos bots (`VoiceReady`, pelos dados
  `audio_durations`; o servidor não tem os arquivos de áudio). Hoje: 11 vozes (7 masculinas, 4 femininas). As 6 vozes
  sem áudio (kozo_f18, kozo_m19, oyaji_f60, yankii_f22, yankii_m20, fierce_f20) voltam sozinhas quando o Marco gerar as
  falas (`docs/VOZES_FALTANDO.md`) e rodar `python tools/gen_voices.py --durations`. Protocolo 36.
- **Voz padrão**: Kaito = `yankii_m35` (a de antes), Aiko = `cool_f30` (antes ela também ficava com a voz masculina).
  Vale para quem nunca escolheu ou tinha escolhido uma voz sem áudio. O servidor troca voz sem áudio pela padrão.
- **Escolha da voz**: passo novo "SUA VOZ NO RÁDIO" no cadastro (logo depois do personagem; 7 passos) e a mesma lista
  na garagem (Mecânica > Buzina), com OUVIR e legenda em cada voz. Sem custo. Vozes de chefe nunca aparecem.
- **Duelo**: no 1 contra 1 o rival fala até 700 m (com efeito de rádio); nas corridas com vários continua 220 m.
- **Abertura do duelo**: quando o rival fala na entrada das faixas, o 2º taiko (o mais baixo) não toca por cima.
- **Log das vozes** (`VOZ_T461`): só com `--voice-log`, a tag de exportação `voice_log` ou build de debug no Android.
  Como hoje todo APK (inclusive o final) sai com `--export-debug`, o log aparece também no final; é só texto no logcat.

## 2026-11-18 · T-479 · Molduras dos chefes (etapa 1, esperando o Marco)

- **Molduras por nível**: fases 1-5 = N1 (simples, sem animação), 6-10 = N2 (mesma ideia evoluída, animada), 11 e 12 =
  moldura única no padrão N2 (Renji Kuroda, Daichi Shirogane). Regra única em `BossFrames.para(personagem, fase)`.
  Sem moldura ou arquivo faltando = moldura genérica do kit, sem erro. Detalhes: `docs/MOLDURAS_CHEFES.md`.
- **Cor nova fora da paleta do kit**: ouro rosado `#e8a48a`, só na N2 da Miyuki Kanzaki (o pedido era "ouro rosado"; o
  bronze do kit é laranja demais). O teste `test_boss_frames_t479` confere que todo SVG das molduras só usa a paleta
  do kit + esta cor.
- **Reika Nakamura, N1: chamas-fantasma rosa** (não azul-violeta como no pedido): azul-violeta é a cor do Ren Kurogane;
  rosa-magenta é a cor dela (cabelo) e o neon do kit.
- **Kanji no selo (A DECIDIR pelo Marco)**: o selo das N2 leva um kanji (鋼 鬼 祭 風 花 季 黒), o que vai contra a regra
  T-309 (sem kanji na interface). Fica numa camada separada: `BossFrames.show_kanji = false` tira o kanji e o selo
  continua vazio. Kanji pendentes de nativo em `docs/REVISAO_JAPONES.md`.
- **Arquivos**: SVG grande (redonda 512x512, retangular 464x580) importado sem perda e com mipmaps (como os brasões do
  kit; a interface do projeto não usa ETC2) + PNG pequeno de 192 px para mapa/cards. Partes animadas em camadas
  separadas (brilho `_glow.svg`, sprite `_fx.svg`), animação por funções puras do tempo (`BossPortraitFx`).
  "Reduzir efeitos" desliga brilho, pulso e partículas; celular = metade das partículas, sem blur.
- **Nome da cena**: `BossPortrait.tscn` em PascalCase porque foi o nome pedido (como `TelaCarregamento.tscn` da T-473);
  o resto do kit continua em snake_case.

## 2026-11-18 · T-463 · "A música é a energia do jogo" (mistura de áudio)

- **Loudness igual em todas as músicas sem mexer nos arquivos do Marco**: `tools/music_loudness_t463.py` (Python do
  Blender: numpy + `aud`) mede cada faixa pela norma EBU R128 / ITU-R BS.1770-4 (LUFS integrado com portas, pico
  real com 4x de sobreamostragem) e grava o ganho de cada uma em `game/data/audio/music_gain.tres` (`MusicGainDef`).
  Alvo **-14 LUFS**, pico **-1 dBTP** (o ganho é cortado se o pico passar; arredondado para baixo em 0,1 dB).
  Quem toca música soma o ganho (menu/telas, música da fase, jingle de vitória/derrota, editor de fases).
  Faixa sem entrada (música nova, silêncio provisório) = 0 dB, nunca erro. Música nova: rodar a ferramenta de novo.
  4 faixas ficam abaixo do alvo porque o pico manda: `f08_reika_n2`, `garage_chill`, `lobby_wait`, `menu_citypop`.
- **Números da mistura num arquivo de dados** (`game/data/audio/audio_mix.tres`, `AudioMixDef`): volumes de fábrica
  Música 100%, Motor 75%, Efeitos 85%, Vozes 100%; player da música -2 dB (era -4); Vozes +2 dB no barramento (as
  falas continuam claras sobre a música mais alta); ducking das falas no máximo **-4 dB** (era -7), desce em 0,10 s e
  volta em 0,25 s (era 0,45 s). Estimativa na corrida (velocidade de cruzeiro): música da fase -21,6 → -16,1 LUFS,
  motor -14,4 → -19,0 LUFS (música passou de 7 LU abaixo para ~3 LU acima do motor); voz sobre a música abaixada +4,9 LU.
- **Barramento novo "Ambient"** (manda para SFX, -3 dB fixo): vento, pneu na estrada, obras, chuva, vida do cenário,
  trens e o som do posto no menu. Segue o slider de Efeitos (sem slider próprio).
- **EQ leve em vez de abaixar tudo**: `AudioEffectEQ6` no começo dos barramentos Engine e Ambient. Motor: 100 Hz
  -1,5, 320 Hz -4, 1 kHz -2,5, 3,2 kHz -1 dB; Ambiente: 100 Hz -2, 320 Hz -4, 1 kHz -1,5 dB; 32 Hz e 10 kHz intactos.
  Medido: o motor cobria a música de 100 Hz a 4 kHz (até +15 dB em 250-630 Hz); depois da mistura nova sobra
  cobertura só no pico de 1,6 kHz do motor (estreito demais para um EQ de 6 bandas) e no 100 Hz (o ronco do diesel,
  cortado de leve de propósito). Custo: 2 EQ de 6 bandas + 1 limitador, código nativo.
- **Limitador no Master** (`AudioEffectHardLimiter`, teto -0,5 dB): com a música mais alta, nada estoura quando tudo
  toca junto.
- **Sliders separados**: Música, Motor (novo; antes o motor seguia os Efeitos), Efeitos, Vozes.
- **Migração das opções**: o arquivo guarda `[audio] mix_version = 2` e a lista `touched` (sliders que o jogador mexeu).
  Slider não mexido segue o valor de fábrica (também se a fábrica mudar de novo); mexido mantém o valor dele. Arquivo
  de antes da T-463: conta como "mexido" só o valor diferente do padrão antigo (Música 0,8, Efeitos 1,0, Vozes 0,9);
  quem tinha mexido nos Efeitos fica com o Motor no mesmo valor (o motor seguia os Efeitos). Limitação: quem mexeu e
  voltou exatamente ao padrão antigo é tratado como "não mexeu".
- **Comparar antes x depois**: `-- --mix=old` volta a mistura de antes (sem ganho por faixa, player -4, sem EQ,
  ducking -7) só naquela execução.

## 2026-11-18 · T-464 · vibração no celular
- Diagnóstico (T-460): permissão VIBRATE ok e opção lida certo; pulsos de 14–28 ms eram curtos demais para muitos celulares.
- Agora (`game/scripts/input/haptics.gd`): pulso mínimo 40 ms; amplitude proporcional à batida (0,3 a 1,0); no máximo 1 vibração a cada 150 ms; raspão (força < 1) não vibra; batida leve curta e fraca, pancada forte até 220 ms.
- Novos gatilhos: contagem (1 toque por segundo), "largou" (200 ms), peça quebrada do jogador (150 ms), carimbo da vitória mais forte (80 ms). Opção "Vibração do celular" desligada = nenhum gatilho dispara (teste `haptics_t464`).
- Teste manual no aparelho: ver docs/CONFERENCIA_MARCO.md, seção T-464.

## 2026-11-18 · T-466 · Todas as caixas de diálogo no padrão do jogo
- **Um componente e um serviço**: todo aviso/confirmação/escolha modal é `DialogoDekotora` (`game/scenes/ui/kit/DialogoDekotora.tscn`),
  aberto só por `Dialogos.mostrar/aviso/confirmar/vip_em_breve` (classe estática, sem autoload: não mexe no `project.godot`).
  Resposta pelo sinal `answered(id)` ou `await`. Lista e regras em `docs/DIALOGOS.md`.
- **Visual pelo kit (T-328)**: placa de aço com rebites, `TitleBand` + `GoldText`, Barlow no texto, `NeonButton` só na
  ação principal (um por diálogo), `Keycap` nas outras, ação que apaga = tecla vinho + faixa vinho + fita zebrada, nunca
  neon. "Chakra Petch" (citada no pedido) não existe no projeto: ficaram as 3 fontes do kit.
- **Kanji no título: opção pronta, DESLIGADA** (`Dialogos.kanji_on = false`) por causa da regra T-309 (sem japonês na
  interface). Mesma situação do selo das molduras da T-479: o Marco decide as duas juntas.
- **Retrato de quem fala** = `BossPortrait` da T-479 (sem mudar o componente); não-chefe usa a moldura genérica.
- **Confirmações "toque de novo"** (APAGAR PERFIL, APAGAR modelo salvo) viraram o diálogo: o 2º toque é o botão do diálogo
  (mesmo número de toques, mesmo resultado; cancelar não muda nada e fecha a tampa da tecla).
- **Fila**: dois diálogos nunca aparecem juntos; o diálogo nasce na cena atual (some com a tela) em `CanvasLayer` 80.
- **Esc / botão B / Voltar do Android** = botão de cancelar; sem cancelar (escolha do piloto da 1ª Campanha) o Voltar não
  faz nada. Nas Opções, "Trocar personagem" ganhou Esc/Voltar = manter o atual (antes não tinha como sair sem escolher).
- **Mantidos de propósito**: toasts da garagem (já no kit; virar janela pediria um toque a mais), telas de conta/cadastro,
  linha de estado da sala online, HUD da corrida, pausa (DESISTIR continua sem confirmação), botões "em breve".
- **Nativos que ficam**: `FileDialog`/`OptionButton` do Modo Criador (`scripts/creator/*`, fora do APK pelo `exclude_filter`)
  e as listas suspensas da sala online (tema escuro) e da cena de teste de vozes. O teste `test_dialogos_t466` falha com
  qualquer nativo novo fora dessa lista.
- **Tooltips** das telas `UiTheme` passaram a usar o vidro escuro do kit (antes: painel cinza padrão do Godot).
- **Restilizados no kit sem mudar a lógica**: diálogo da Campanha (`DialogueBox`: placa de aço, PULAR em tecla), reação do
  chefe (`ReactionBox`: vidro, como o Oyassan), dica do mapa (`MenuMapTip`). Vozes e retratos não mudaram.
- **Prêmio da Campanha**: por enquanto no diálogo (dinheiro em LED, Fama, miniaturas); a tela de prêmio nova é a T-467.

## 2026-11-19 · T-483 · Prioridade da fala do chefe (auditoria das vozes dos 7 chefes)

- **Entrada, vitória e derrota do chefe tocam sempre.** Para voz de chefe (`VoiceDef.uso = "chefe"`), nesses 3 momentos
  o `VoiceDirector` não sorteia (antes: chance × `chatty`, o Daichi pulava ~40%), ignora a regra "1 fala a cada 8 s",
  corta a fala de um rival comum ou a fala de corrida do próprio chefe e, se o jogador estiver falando, espera até 6 s
  (`VoiceRules.boss_pending_s`). Na chegada fala pelo rádio de qualquer distância (na largada vale a regra de 700 m da T-461).
  O botão VOZ do jogador não corta a fala de chegada do chefe.
- **Para todo o resto a regra de 8 s continua**, e rival comum, corrida rápida e online não mudaram (o servidor usa o
  mesmo diretor e só manda ids: protocolo continua 36).
- Fala de chefe ganha de fala de rival comum no mesmo instante (+5 na pontuação).
- "Falas fortes" desligada: se todas as falas do chefe para um gatilho forem fortes, ele usa uma fala leve de situação
  parecida (`VoiceBank.MILD_FALLBACK`: provocação → aceleração → entrada). Caso real: as 3 provocações do Daigo são fortes.
- A reação do chefe na tela de resultado para a fala que ainda estiver tocando da corrida.
- `fx_pitch`/`fx_speed` dos chefes continuam valendo só na prévia do editor (o Marco aprovou as vozes como estão).

## 2026-11-19 · T-484 · Escolha da voz do jogador sem nome técnico

- **Uma tela só para escolher a voz**, componente do kit `VoicePicker` (`scenes/ui/kit/VoicePicker.tscn`): abas
  MASCULINAS / FEMININAS (abre na aba da voz atual) e um cartão de vidro por voz (alto-falante desenhado, nome, ▶).
  Usado no cadastro (passo "SUA VOZ NO RÁDIO"), na garagem (Mecânica > Buzina) e, depois, no Perfil (T-485).
- **Ouvir (▶) não escolhe; tocar no cartão escolhe** (e também toca a amostra). A legenda da amostra aparece dentro do
  cartão que tocou (na garagem a lista é longa e uma caixa embaixo ficaria fora da tela). A janela de rádio embaixo
  da lista (T-461) saiu.
- **Nunca aparece id nem nome de arquivo.** Até o Marco aprovar os nomes, o cartão diz "Voz N" (número fixo por aba,
  guardado nos dados, que não muda quando uma voz nova fica pronta). Nomes propostos em `docs/NOMES_VOZES.md`;
  `names_approved = true` em `game/data/voices/player_voices.tres` liga os nomes (o "Voz N" fica pequeno embaixo).
  Fora do cartão (resumo do cadastro, Perfil) a voz aparece como "Voz 3 · masculina".
- **Fonte = só o banco de vozes comuns** com todas as falas gravadas (`VoiceReady`), como na T-461. As 7 vozes de chefe
  ficam numa **lista de bloqueio nos dados** (`blocked`), checada também em `VoiceReady.selectable` (GameState e
  servidor): mesmo que um dia virem voz "jogador" por engano, não entram. Um teste falha se uma voz de chefe faltar na
  lista ou aparecer para o jogador.
- **Amostra = a fala 28** ("Abre caminho! Vou mostrar a alma do Dekotora!") em todas as vozes: mesma frase, dá para
  comparar só o jeito. Não é fala forte. Trocável por voz (`sample_line`).
- **Gênero**: todas as 17 vozes confirmadas (biblioteca do ElevenLabs marcada male/female + descrições). Voz nova sem
  gênero claro entra com `gender_confirmed = false` e vai para a lista "a confirmar" do doc.
- Padrão para quem não escolheu continua o da T-461 (Kaito = Voz 1 masculina, Aiko = Voz 1 feminina). Trocar a voz
  vale na próxima corrida (o botão VOZ e a roda usam a voz do perfil). Multiplayer continua mandando só o id da voz:
  **protocolo continua 36**. Chaves de i18n que ficaram sem uso saíram (`voice.label`, `voice.listen`, `voice.arch.*`,
  `garage.voice_m/f`).

## 2026-11-19 · T-485 · Menu de Perfil do jogador (foto, nome, voz, Carreira)

- **Entrada**: a foto do jogador no canto de cima do menu principal (antes das placas de dinheiro e Fama). Tela no kit
  (placa de aço, faixa PERFIL em ouro, abas FOTO / NOME / VOZ / CARREIRA, um neon só = TROCAR NOME). **Sem kanji** no
  título (regra T-309; o kanji dos diálogos segue desligado esperando o Marco).
- **Foto = avatar da galeria (dados) ou foto do aparelho.** Galeria em `game/data/profile/avatars.tres`: rostos dos 2
  protagonistas + 12 bustos provisórios feitos por código (`tools/gen_avatars_t485.py`, sem Meshy). Arte própria entra
  trocando o arquivo no `.tres` (o id fica). Sem escolha = rosto do protagonista. As cores de pele/cabelo dos bustos
  são "arte do mundo" como os retratos (fora da paleta da interface, que vale para as peças do kit).
- **A foto do aparelho nunca sai do aparelho**: seletor de arquivos nativo do sistema (`DisplayServer.file_dialog_show`,
  sem plugin), corte quadrado, 256 px, `user://profile/avatar_photo.png`. No save só `perfil.photo = true`.
  **Multiplayer: os outros veem só o avatar da galeria** (descritor `avatar` = id; servidor aceita só ids da galeria).
  **Protocolo 37** (descritor + ação `set_avatar`). PRECISA MARCO se quiser liberar a foto própria online.
- **Onde a foto aparece**: faixa do jogador na abertura do duelo (no lugar do piloto desenhado; bots continuam com o
  desenhado), mapa da Campanha (em cima do caminhãozinho), fim da faixa do título da vitória/derrota (não aumenta a
  altura da placa), menu e Perfil. O diálogo da Campanha continua com o retrato do personagem da história.
- **Nome**: o mesmo filtro do cadastro (T-456). Primeira troca grátis; as seguintes custam só com o interruptor
  `perfil_troca_nome_custo` (DESLIGADO) e um preço no stub `ProfileCoins` (0: economia congelada). PRECISA MARCO: preço.
- **Carreira**: `profile.stats` com **versão própria** (`schema = 1`), sem subir `SAVE_VERSION` (continua 2): um
  servidor antigo descartaria um save com versão maior. Save antigo: o histórico preenche o que dá (Campanha, últimos
  10 fretes, peças pagas) e o resto começa em zero com "* contado desde a versão 0.1.0". "Perdido com danos" = quanto o
  dano novo da corrida custa para consertar (não é cobrado ali; o reparo pago entra em "gasto"). Tempo de jogo só no
  jogo com tela. Corrida online conta na cópia do servidor.
- **Reservado**: `perfil.titulo_atual`, `perfil.titulos_ganhos`, `perfil.moldura_atual` (vazios, sem tela).

## 2026-11-19 · T-462 · Desempenho no celular (montagem em etapas, threads, aquecimento, pool)

- **Montagem da corrida em etapas** (`StagedBuild`, `scripts/ui/loading/staged_build.gd`): o mesmo código e a mesma ordem
  do `_ready` antigo, dividido em 18 etapas com nome (as marcas `LOAD_T208` continuam). Com a tela de carregamento
  (`SceneFader`), offline e sem flag de depuração, roda **uma etapa por quadro**: a tela anima de verdade e a barra é o
  progresso real. Testes, headless, servidor e **online** montam tudo de uma vez como antes (online: as mensagens da
  rede não podem chegar numa corrida pela metade). Qualquer flag de captura/depuração fora da lista
  `StagedBuild.STAGED_OK_FLAGS` = jeito antigo. `--sync-build` força o antigo, `--staged-build` força as etapas.
- **Aquecimento dos shaders na tela de carregamento**: o `ShaderWarmup` (T-362) agora roda em "modo carga" atrás da
  tela opaca, com lotes grandes, antes da abertura do duelo aparecer (corrida), e também no **menu na 1ª abertura** e na
  **garagem** (`ShaderWarmup.warm_behind_screen`). Antes ele rodava durante a abertura e era ele que dava os picos de
  100–145 ms do primeiro segundo. Limite de 10 s na tela (`LOAD_MAX_S`); o que sobrar continua na abertura em lotes
  pequenos.
- **Geometria da estrada, da outra pista e do terreno numa thread** (`BuildThreads`, `WorkerThreadPool`): a thread só
  calcula arrays (nada de nó, RenderingServer ou cache estático); os nós são criados de volta na thread principal, na
  mesma ordem. Conferido por hash: a malha é **idêntica** com e sem thread nas 3 rotas (`tools_dev/probe_road_build_t462.gd`).
  `--no-build-threads` desliga para comparar.
- **Pool de efeitos** (`NodePool`): faíscas, pedaços, clarões, fumaça do motor e da freada, pisca-alerta, fumaça e
  triângulo do carro acidentado são criados na montagem e só mostrados/escondidos na corrida. O trânsito já era um
  conjunto fixo (T-183). Pedaço quebrado = caixa de 1 m escalada (antes um `BoxMesh` novo por pedaço; mesma aparência).
- **Sem leitura síncrona na corrida**: as vozes de TODOS os caminhões da corrida (antes só jogador e rival) são lidas em
  segundo plano na montagem; `AudioBus.sync_loads` e `VoiceCache.sync_loads` contam qualquer leitura na hora; o teste
  `test_perf_t462` corre 10 s com voz e batida e exige 0, e falha se aparecer `load()` novo em código da corrida fora
  da lista de funções de montagem.
- **Não mudou**: aparência (mesma malha, mesmos materiais), import das texturas (já ETC2 com mipmaps no 3D; UI sem
  compressão de vídeo de propósito), luzes e sombras da Média (sol sem sombra na Média, farol só à noite) — propostas
  para o Marco decidir em `docs/DIAG_CELULAR_2026-11.md`, seção 8. Protocolo continua 37.

- **Preço dos 5 sons de motor (T-506, 2026-11-26)**: o Marco confirmou **250 💎** (raro, IENE_OU_GEMA: também 30.000 ¥ hoje). Os 5 `.tres` já estavam assim; nomes ainda por aprovar.

- **Decisões da loja aprovadas pelo Marco ("aprovado tudo", 2026-11-26)** — valem como a proposta de `docs/LOJA_PROPOSTA.md`:
  1. Preços em R$ com asterisco: baú 119,90; carga cheia 249,90; estreia 9,90.
  2. Qualquer cabine serve em qualquer baú, exceto a Canter; motor comprado vale em mais de um caminhão.
  3. Na migração, a mecânica é copiada para os caminhões existentes.
  4. Cabines continuam todas grátis por enquanto.
  5. O VIP também paga os 100 💎 da troca de nome.
  6. Visual do mês do VIP: lista de 6 itens de interior (nov/2026 a abr/2027).
  7. Modo foto só para VIP.
  8. Lugar do prédio da Loja, posição da faixa LOJA no menu e lista de EXTRAS como propostos.
  9. Nomes dos 5 sons de motor: Trovão V8, Seda Turbo, Estradeiro, Cano Cantor, Marimbondo (preço 250 💎).
  Ainda aberto (precisa ouvir): quais cabines do T-505 refazer e se preparado/V8 recebem sons da cabine.

## 2026-11-26 · T-509 · A grade de cor só oferece o que muda a peça

- Auditoria (`docs/AUDITORIA_COR_T509.md`): a cor L/R **era aplicada** em todas as peças da oficina, mas a grade oferecia
  18 cores em toda peça, e muitas só mudavam papéis que a peça não tem (548 das 3.690 opções iguais a outra; 6 peças sem
  nada pintável; 15 grades de LED/neon em peças sem LED/neon montado).
- **Regra nova (só garagem)**: a grade de cor mostra uma opção por visual diferente NESTA peça (do grupo igual fica a cor
  atual, senão a de fábrica, senão a mais barata); a amostra mostra o papel de maior área (painel quando não há corpo) e
  a faixa = luz de fábrica da cor ou 2a cor; cromo sem 2a cor ganha faixa escura. Grade de LED/neon e "Modo das luzes" só
  com LED/neon montado. Peça sem corpo nem painel = aviso "Cor fixa" (a grade de luz continua se houver luz).
- Fonte: tabela medida `game/assets/vehicles/dekotora/truck/part_color_roles.json` (`PartColorRoles`), refeita por
  `tools_dev/audit_color_t509.gd -- --write-roles`; o teste `part_color_t509` acusa tabela velha.
- **Não mudou**: montagem/material das peças, corrida, perfis (cor já comprada continua), servidor (aceita qualquer cor,
  como antes) e protocolo. `PartLights.has_lights` passou a usar a tabela (o servidor recusa modo das luzes em peça sem luz).
- **Pendente (Marco)**: painel das peças sem corpo usar a cor principal; cromo pintável em frisos/trilhos/para-choques
  cromados; máscara de pintura nas 3 peças da Meshy sem nada pintável (Blender); âmbar fixo virar LED da peça.

## 2026-11-26 · T-510 · Decisões do Marco sobre a cor das peças (T-509)

- Peças só com painel ficam com 5 cores; as 3 peças da Meshy sem nada pintável ficam com cor fixa; lâmpadas âmbar
  fixas continuam âmbar.
- **Frisos frontais, Frisos cromados triplos e Trilhos cromados são pintáveis**: catálogo `mat`/`m`/`trim` = `deco_body`
  (trilhos: `motif_m` pinta o enfeite do .glb, nova opção do `SkirtFit`); geradores `front_t272.py`/`skirt_t265.py`
  iguais. Cor de fábrica cromo/ciano = cromo (visual de fábrica igual).
- **Ninguém perde o visual**: `ChromePaint.migrate` (uma vez por perfil, `chrome_paint_t510`; perfil novo já nasce com a
  marca) tira a cor guardada nessas 3 peças antes da T-510 e devolve o preço dela (a de fábrica não); `RivalDef.styles_for`
  e `RivalLevelDef.from_legacy` não passam a cor única do rival antigo para elas. Níveis salvos no editor com estilo por
  peça não mudam. Protocolo igual (o servidor roda a mesma migração ao adotar o perfil).

## 2026-11-26 · T-511 · Chefe 1 passa a ser o rival `boss_kanto_02`

- O chefe 1 (Daigo Tanaka) passou a ser o rival `boss_kanto_02` (a pasta do Marco).
- Apontam para ele: f01, f06, `daigo_tanaka`, a rota `kanto_3_mountain`, as pinturas *ryu* e o kit `kit_daigo`.
- `IdAliases.RIVALS` mantém `"boss_kanto"` -> `"boss_kanto_02"`: saves antigos e chamadas com o id velho continuam achando o chefe.
- Rival ausente (apagado ou renomeado sem alias) vira bot genérico com aviso, via `RivalCatalog.find_or_stub(id, onde)`; o menu não quebra.

## 2026-11-26 · T-514 · Visão de dentro da cabine também no celular (botão do volante)

- **Antes**: no celular a 1ª pessoa (T-325) só ligava segurando o botão CÂMERA por 0,45 s (gesto escondido) ou por
  Opções > Gráficos > "Começar a corrida dentro da cabine". O ícone do volante ao lado do ícone de câmera existe só no PC:
  desde a T-362 o HUD do celular não mostra esses ícones.
- **Agora**: botão redondo com o **volante**, logo **acima do botão CÂMERA** (mesma coluna, lado dos pedais; no modo canhoto
  ele vai junto para o outro lado). Um toque liga ou desliga a visão de dentro. O botão fica aceso em dourado enquanto você
  está dentro. Segurar a CÂMERA continua funcionando, e tocar na CÂMERA lá dentro volta para fora (igual à tecla C).
  A escolha continua gravada (`Settings.cockpit_view`): a próxima corrida começa onde você parou.
- **Opção nova**: Opções > Controles > Toque > "Botão da visão de dentro" (`Settings.touch_cockpit`, ligado por padrão).
  Desligada, o botão some e o HUD se reorganiza na hora.
- **Escolha do Claude (posição)**: acima da CÂMERA porque fica no alcance do polegar direito, longe do caminhão e das faixas,
  sem cobrir os pedais, as setas nem o painel (o velocímetro grande do HUD já some dentro da cabine no celular). Outras
  posições possíveis: (B) virar mais uma câmera no ciclo do botão CÂMERA (sem botão novo, mas são até 6 toques para chegar),
  (C) no canto de cima, ao lado da PAUSA (longe do polegar). Para trocar: `TouchLayout.build` em
  `game/scripts/input/touch_layout.gd` (bloco `out["cockpit"]`); os testes `touch_t362`, `hud_t202` e `touch_cockpit_t514`
  conferem que nada se sobrepõe.
- **Só visual local**: nada na simulação nem na rede, online funciona igual, **protocolo não mudou**. Sem `load()` novo: a
  cabine já é montada no carregamento (T-325).

## 2026-11-26 · T-513 · Músicas dos fretes: 10 rotas de frete, cada uma com a sua música

- **10 rotas de frete** (`game/data/freight_routes/r01..r10.tres`, `FreightRouteDef`, que É um `StageDef`: duração, referência,
  calibração e avisos do editor são o mesmo código das fases). Fonte única: `tools/gen_t513_fretes.py` (cria as rotas, as
  linhas r01..r10 do `tools/musicas.csv` e os nomes pt/en; numa rota que já existe só troca as linhas da música).
- **Duração = música + 2 s** (`margin_s` da rota, padrão `FreightRouteDef.FREIGHT_MARGIN_S` = 2; as fases dos chefes
  continuam com 5 s). Mesma calibração (bot de referência, ±2 s): `tools_dev/calibrar_pista.gd` calibra fases + rotas
  (`--freight` só as rotas; `--only=r03` uma). A carga não muda a pista. O trânsito da rota entra no tempo do bot.
- **Prazo do frete** = referência da rota × 1,2 (`deadline_mult`; perecível × 0,8), igual à folga de antes (`RouteDef.DEADLINE_SLACK`).
- **Música no frete** = a regra das fases (`RaceAudio`): começa no verde, segue o relógio, sem repetir, sem punição; chegou
  antes = crossfade para o resultado. Sem arquivo = a música de antes (`FreightRace.stream_of` = null).
- **Mercado**: o contrato continua com `route` = trecho base (Fama, rival, cidades, cansaço, recordes e saves antigos
  não mudam) e ganha `froute` = a rota de frete. O sorteio das CARGAS é o mesmo da T-145 (mesma semente); a rota sai de um
  fluxo de sorteio separado: por trecho, rotas embaralhadas, uma diferente por contrato, sem a última feita
  (`contracts.last_froute`, gravada ao fim de todo frete, ganho ou perdido). Quadro salvo antes da T-513 é sorteado de novo
  uma vez. Continua 2 contratos por trecho liberado (sem mudança de economia). Fase da Campanha tira o `froute` do contrato
  (corre a pista e o prazo da fase).
- **Escolha do Claude (variedade)**: as fases dos chefes já usam 9 das combinações trecho + hora/clima e, sem chuva, só
  sobram costa à noite, viaduto de dia e montanha de dia. Com chuva em só 2 rotas, 10 rotas diferentes só fecham com mais
  uma diferença: o **trânsito** (leve, normal, pesado; `FreightRouteDef.traffic`). Nenhuma rota repete combinação de chefe;
  nenhuma repete outra rota (trecho + hora/clima + trânsito). Resultado: costa 4 (noite ×3, noite com chuva), viaduto 3
  (dia ×2, entardecer com chuva), montanha 3 (dia ×3). Alternativas para o Marco: liberar o **amanhecer** (`dawn`, já existe e
  nunca foi usado) ou aceitar repetir hora/clima de chefe (música e comprimento já são outros). O Modo Criador troca trecho,
  hora/clima e trânsito de cada rota.
- **Arquivos**: `.ogg` em `game/assets/audio/music/frete/frete_NN.ogg` (número da ROTA, não da faixa original; a tabela está no
  CSV). Os 10 `.mp3` originais foram MOVIDOS para `docs/Fretes/` (cópia conferida por md5 antes de tirar de `game/`; fora do
  Git como `docs/Personagens/`): o APK não leva o mesmo áudio duas vezes. Volume: ganho no jogo para -14 LUFS
  (`music_gain.tres`, T-463; `music_loudness_t463.py` agora mede também `music/frete/`).
- **Prévia de 10 s** na folha do frete (`MusicPreview`: começa a 30% da faixa, abaixa a música do menu e devolve no fim).
- Interface: o nome da rota aparece sem kanji (T-309); o kanji fica só no dado (`kanji`, dica no editor). Nomes sem "Shōnan"
  e "Hakone" (já são das fases dos chefes).
- **Correção no "recalibrar tudo"**: `tools/gen_t370_data.py` regravava SEMPRE `game/data/characters/*.tres` com uma tabela
  velha (desfazia as vozes `chefe_0N` da T-483 e o retrato `chefe1` da T-420). Agora só cria o personagem que falta;
  `--characters` regrava todos (use só se a tabela for atualizada).

## 2026-11-27 · T-518 · Fretes com escolha livre da rota, amanhecer nas rotas, chefe 1 aceita perfil novo, aprovações

- **Nomes das 10 rotas de frete**: aprovados pelo Marco como estão (T-513).
- **Variedade (decisão do Marco: liberar o amanhecer)**: o amanhecer (`dawn`, `data/time/dawn.tres`, só seco) passa a
  existir nas rotas de frete (`RaceClimate.DAWN` e `RaceClimate.FREIGHT_IDS`, a lista do editor das rotas). A sala online, a
  corrida rápida e as fases dos chefes continuam sem ele (`IDS` e `CAMPAIGN_IDS` iguais). Rotas novas: r01 Praia de Chigasaki,
  r05 Baía de Tóquio e r08 Lagos do Fuji **de amanhecer**; r10 Subida de Gotemba **dia com chuva** (escolha do Claude, para
  equilibrar as horas). Ficam: costa 4 (amanhecer, noite ×2, noite com chuva), viaduto 3 (amanhecer, dia, entardecer com
  chuva), montanha 3 (amanhecer, dia, dia com chuva). Por hora: amanhecer 3, noite 3, dia 3, entardecer 1. Nenhuma rota repete
  combinação de chefe. **Só uma repetição entre rotas**: r02 Porto de Odawara e r04 Noite de Atami são costa à noite (trânsito
  normal × pesado). Não dá para evitar sem trocar trecho ou nome: os chefes deixam só 3 combinações livres na costa (noite,
  noite com chuva, amanhecer) para 4 rotas, e "Noite de Atami" pede a noite. A hora/clima não muda o tempo do bot: a
  calibração das 22 pistas deu os mesmos números (conferido rodando tudo; erro ≤ 0,47 s).
- **Escolha livre da rota (decisão do Marco; desenho do Claude)**: a rota deixa de ser sorteada. O quadro continua o
  mesmo (2 contratos por trecho liberado, mesma semente, mesmas cargas e valores: economia congelada) e o jogador escolhe a
  rota: a placa da esquerda do Mercado lista as **10 rotas por trecho** (nome, hora/clima com ícone, trânsito, km, duração
  m:ss, ▶ prévia de 10 s e o carimbo **FEITA ×N** com o melhor tempo); tocar numa rota abre **embaixo dela as cargas do
  trecho** (as etiquetas de sempre, já com a rota escolhida) e a folha da direita mostra a carga escolhida; ACEITAR corre a
  carga na rota escolhida (`Contracts.with_route`: cópia do contrato com `froute` e o prazo da rota; o quadro salvo nunca
  muda). Por que assim: é o menor desenho que mantém cargas, regras de carroceria/peso/rival, valores e a folha da T-334
  exatamente iguais (contratos fixos por rota seriam 10 cargas no quadro em vez de 6: mais escolha = mais dinheiro). Rotas de
  trecho bloqueado aparecem em vidro (não abrem, mas a prévia toca). Ao abrir o Mercado, abre sozinha a **primeira rota ainda
  não jogada** que tem carga (e a lista rola até ela). Trecho liberado sem carga no quadro salvo = quadro novo (como ATUALIZAR).
- **Rotas já jogadas no perfil**: `profile.freight_routes` = `{"v": 1, "routes": {"r03": {"n", "won", "best", "len"}}}`
  (`FreightPlays`). `n` = corridas terminadas na rota (entregou ou não; `--start=` não conta), `won` = entregas, `best` = melhor
  tempo de uma ENTREGA e `len` = comprimento da pista em que foi feito (música nova esconde o tempo velho, como o recorde dos
  trechos). Carimbo "FEITA ×N" conta as corridas; o melhor tempo só aparece com entrega. **SAVE_VERSION continua 2** (chave nova
  só acrescenta; save antigo lê "nada jogado" e migra uma vez a partir do histórico das 10 últimas entregas, que trazem
  `froute` desde a T-513). Sai `contracts.last_froute` (fica no save antigo, ninguém lê). **Protocolo de rede não mudou.**
- **Testes trocados**: "nunca todos na mesma rota" e "rota recém-jogada não volta" saíram; entraram "o quadro não sorteia rota
  e a escolhida vale (prazo da rota)", "rotas jogadas no perfil (salvar/abrir, derrota, depuração, migração)" e "tela com as
  10 rotas, carimbo e melhor tempo". Continuam: música do frete e prazo seguem a rota.
- **Chefe 1 (Daigo Tanaka, `boss_kanto_02`) aceita perfil novo**: Fama e Destaque mínimos **0 / 0** (as duas linhas saíram do
  `rival.tres`, padrão 0, igual ao `boss_kanto` antigo desde a T-431). Por quê: a fase 1 é a porta de entrada (`fame_required`
  0) e o requisito do rival vale para TODAS as fases dele (f01 e f06); a curva dos outros chefes é "Fama do rival = Fama da
  1ª fase dele, Destaque um pouco acima" (Reika 15/25 na f02 de Fama 15, Takeshi 35/50, Ren 60/80, Miyuki 90/110, Renji
  130/140, Daichi 180/180). A revanche f06 continua pedindo Fama 100 pela própria fase. O 60/140 de antes travava a fase 1
  num perfil novo (testes `campaign_t313` e `rival_figure_t301` falhavam). Efeito extra: os fretes da montanha
  (`kanto_3_mountain`, rival = chefe 1) não são mais recusados pelo rival (o trecho continua pedindo Fama 60), como antes da T-511.
- **Aprovações do Marco (2026-11-27)**: cores das peças (T-509/T-510) aprovadas como ficaram; sons de motor (T-505/T-506)
  aprovados: só `cab_curta` fora do jogo (já aplicado) e os outros 5 à venda.

## 2026-11-27 · T-519 · APK completo e APK DEMO (pedido do Marco: "vamos gerar um APK completo do jogo e outro para DEMO")
- **Conteúdo da demo (decisão do Marco)**: 4 chefes só no nível 1 = fases **f01–f04** (Daigo Tanaka, Reika Nakamura, Takeshi
  Mori, Ren Kurogane). Sem revanche/nível 2 (f06–f10), sem Miyuki (f05), Renji (f11) e Daichi (f12). Nada sai do jogo completo.
  Sem compra com dinheiro real (`compra_real` continua travada no código) e **economia congelada** (só `data/economy/flags.tres`,
  todos desligados; Opções > Avançado e `--eco=` não valem na demo).
- **Como (escolha do Claude, orientada a dados, sem forkar código)**: a demo é a MESMA build com a feature tag de exportação
  `demo` (preset **"Android Demo"**, `custom_features="demo"`). A tag liga `data/edition/demo.tres` (`EditionDef`: lista de
  fases, chaves de texto, `freeze_economy`), lido por `GameEdition` (`scripts/data/game_edition.gd`). No PC: `-- --edition=demo`.
  Sem a tag = `EditionDef.new()` = jogo completo, igual a antes.
  - `CampaignProgress`: fase fora da edição = "locked" com o motivo **"No jogo completo"** (mesmo se um save do completo a
    venceu); `next_stage` só olha as fases da edição (demo vencida = `null`); `counts` = x/4 na demo.
  - Aviso **"Demo: chefes 1 a 4"** (`DemoBadge`): no topo da tela de título (T-521, que mostra "Versão 0.1.0-demo"), embaixo
    no meio do menu inicial (o topo tem o logo e as placas) e no cabeçalho da Campanha.
  - Tela da Campanha: com os 4 vencidos
    a revanche é com o chefe 4 (Ren, f04), nunca a f12; ao vencer a f04 pela 1ª vez, depois do prêmio, abre a caixa **"Fim da
    demo"** (o que o jogo completo traz; OK fecha e o jogo continua: fretes, garagem, corrida rápida e revanches).
  - Fretes, corrida rápida, garagem, loja de ¥ e online: iguais ao completo (o Marco não pediu corte).
- **Save compatível**: a edição só esconde/tranca; nunca escreve no perfil. Um save do completo aberto na demo volta intacto
  ao completo (teste `test_full_save_opened_in_demo_is_not_changed`). SAVE_VERSION e protocolo não mudaram.
- **Pacote e login (escolha do Claude, menor risco)**: **mesmo pacote `com.gdm.chromedynasty`**, mesma chave de debug, mesmo
  `version/code` (1); só mudam o nome do app ("Chrome Dynasty Demo") e a versão ("0.1.0-demo"). Por quê: o Client ID Android
  do Google é por pacote + SHA-1; com o mesmo pacote o login Google que já está cadastrado funciona na demo sem nada no
  Google Cloud, e a conta e o save são os mesmos (o `user://` é por pacote). Contra: demo e completo **não ficam instalados
  lado a lado** (instalar um substitui o outro, mantendo o save). Pacote separado `com.gdm.chromedynasty.demo` exigiria o
  Marco cadastrar outro Client ID Android (pacote novo + SHA-1) e daria save separado: não feito.
- **Tamanho da demo**: a demo leva os mesmos arquivos do completo. Os arquivos dos chefes 5–7 somam ~30 MB (de ~447 MB) e
  tirá-los quebraria um save do completo aberto na demo (pinturas/peças exclusivas instaladas sem o arquivo); não compensa.

## 2026-11-27 · T-521 · Tela de título em toda abertura (pedido do Marco: "a tela de login com aquela imagem que selecionamos, e toda vez que entrar no aplicativo...")
- **Decisão do Marco**: tela inicial em TODA abertura com `game/assets/ui/title/title_truck_pc.png` e botão de entrar; a
  sessão fica lembrada (um toque entra, nunca pedir Google de novo); convidado continua (login obrigatório NÃO); "Entrar com
  Google" / "Ligar ao Google" opcional na tela; 1ª abertura mantém a boas-vindas/cadastro da T-456 depois do título.
- **Escolhas do Claude**:
  - O título é uma camada POR CIMA do menu (`main_menu.gd`, CanvasLayer 10, abaixo da tela de carregamento): o pátio 3D
    carrega e aquece atrás, então ENTRAR mostra o menu na hora (sem segunda tela de carregamento). "Toda abertura" = 1º
    menu da sessão (voltar da corrida não mostra de novo; voltar do segundo plano no Android não é abertura).
  - Botão principal = neon (1 por tela) no canto de baixo à direita (DIRECAO_UI, polegar); texto ENTRAR no PC e TOQUE PARA
    JOGAR no celular (en: START / TAP TO PLAY); tocar em qualquer lugar da imagem também entra.
  - Conta discreta embaixo à esquerda: "Jogando como convidado" / "Conta Google: <nome>". O nome vem do perfil Google
    (`full_name`, senão `name`, senão e-mail), guardado num campo NOVO e aditivo da sessão criptografada
    (`AuthSession.display_name`); sessão antiga sem o campo mostra o nome do piloto. Nada mudou no save nem na rede.
  - A tecla do Google NÃO aparece na 1ª abertura (a boas-vindas pergunta logo depois: sem pergunta dupla e sem o caso
    "jogador antigo liga o Google antes de responder a boas-vindas"), nem para conta Google, nem sem o `client_config.json`.
  - Versão = `application/config/version` ("0.1.0", novo no `project.godot`), mostrada como "Versão 0.1.0".
  - Enquadramento: só existe a imagem de PC (16:9, 1672x941). 16:9 = imagem inteira; telas mais largas (20:9) = a imagem
    fica até ~5 % menor que "cobrir" para o topo do caminhão e o logo ficarem acima dos botões, e as faixas finas dos
    lados mostram uma cópia escurecida da própria imagem com a emenda suavizada. Nunca estica. Mipmaps ligados na
    importação da imagem (fica nítida reduzida em 960x540).
  - As placas スピード / 伝説 pintadas na imagem são "mundo" (letreiro neon do cenário) pela regra da T-309: ficaram.

## 2026-11-30 · T-522 · Teto do baú "colado" na garagem (pedido do Marco: "corrigir reflexo do caminhão-baú na garagem, parece colado/refletindo o teto")
- **Causa real (achada nesta tarefa)**: no modelo do baú (`blender/scripts/truck3d/body.py`, `_box`) a placa de aço do teto
  (`roof_panel`) e o bloco cromado do contorno (`trim_top`) têm o topo EXATAMENTE na mesma altura. As duas faces brigavam
  pela profundidade (z-fight): em alguns triângulos ganhava o cromo (mancha branca do matcap, que acompanha a câmera), em
  outros o aço, num desenho de triângulos que mudava com a câmera. Era o "colado". Vale para os baús base/leve/longo
  (e os das cabines trocáveis).
- **Escolhas do Claude**:
  - Na garagem (só dentro do galpão: `GarageStage` → `TruckNode.chrome_hall` → `ChromeMatcap.apply(..., hall=true)`), o
    cromo usa o material `ChromeHall`: as faces de cromo viradas para cima ficam 6 mm mais baixas (shader, `seat`), então
    a placa de aço do teto sempre aparece, com o contorno cromado em volta, como o modelo foi desenhado. Sem mexer nos 18
    `.glb` nem no Blender.
  - Ainda no `ChromeHall`: as outras faces de cromo viradas para cima (contorno do teto, peças cromadas de teto, para-choque)
    refletem o galpão de verdade (painéis de LED, treliças, paredes) em vez da mancha pintada do matcap: o reflexo desliza
    quando a câmera gira. Só conta, sem textura nova nem luz nova: mesmo custo no celular. As faces de lado continuam com o
    matcap de antes.
  - Corrida, menu e servidor: **sem mudança** (o padrão é `chrome_hall = false`; o material da corrida é o mesmo de antes).
    O modelo do baú é o mesmo na corrida (o z-fight existe lá, mas a câmera quase não mostra o teto); corrigir lá fica
    para o Marco decidir (ver T-522 em CONFERENCIA_MARCO).
  - Clipe da montagem do site (`clip-build*`) e pôster do trailer refeitos com a correção; fotos dos chefes e trailer ficam
    como estão (teto quase não aparece nas fotos; refazer o trailer custa ~1 h de máquina e ~140 MB no Git).

## 2026-11-30 · T-525 · Nome correto no letreiro da garagem (pedido do Marco: "ajusta o nome dentro da garagem também, coloca correto")
- O letreiro neon do galpão dizia "KAIDO GARAGE" (nome de trabalho antigo). Agora: **"CHROME DYNASTY GARAGE"**, numa linha só,
  com a MESMA altura de letra de antes (1,8 m, fonte Rajdhani Bold, rosa neon `hall_neon_pink`), placa 16,6 m.
- **Escolhas do Claude**: a placa e o texto vieram 0,5 m para a frente (na frente dos pilares da parede do fundo): o pilar
  do meio cortava o letreiro antigo entre o "O" e o "G" e cortaria o nome novo no meio de uma palavra.
- `garage_hall.glb` regerado pelo script (`blender/scripts/build_garage_env.py`): conferido que o script sem a troca gerava
  o .glb commitado byte a byte, e que depois da troca só as malhas do letreiro (`hall_neon_pink`) e da placa (`hall_roof`)
  mudaram (geometria, normais e texturas iguais no resto).
- O nome antigo continua (não visível ao jogador, não mexido): pasta de dados `app_userdata/Kaido Bakuso` (perfil não pode
  sumir), descrição do `project.godot`, nome da regra do firewall do servidor (`tools/firewall_servidor.ps1`), nomes de
  vozes no ElevenLabs, andon 街道爆走.
- Trailer, pôster do trailer e o laço antigo mostravam "KAIDO GARAGE"; o clipe da montagem do site foi regravado (T-522).

## 2026-11-30 · T-526 · Teto do baú corrigido também na corrida (aprovado pelo Marco: "ajuste barato no shader do cromo", sem regerar os 18 .glb)
- **Corrida, menu, abertura do duelo, resultado, visualizador de peças** (todos usam `ChromeMatcap`): as faces de cromo viradas
  para cima recebem a PROFUNDIDADE do mesmo plano **1 mm** mais baixo. Cada vértice desliza na própria linha de visão da câmera
  (cobre exatamente os mesmos pixels: nenhum buraco, nenhuma fresta, mesmo contorno); só o empate com o aço some. A placa de
  aço do teto do baú fica sempre por cima, com o contorno cromado em volta, como na garagem. Custo: umas 10 contas por vértice
  só no cromo (desprezível no celular). Forward+ e Compatibility conferidos.
- **Por que 1 mm e não 6 mm** (achado nesta tarefa, auditoria de geometria `game/tools_dev/chrome_seat_audit_t526.gd` em
  360 modelos): os scripts das peças colocam frisos e barras cromadas **2 mm** acima da superfície (`off=0.002`) justamente para
  não brigar. Com 6 mm, 289 pares "escondidos" apareciam (frisos do para-choque `fb_wrap_*`, foguetes, escadas, peças dos chefes)
  e o foguete do Renji (`rocket_deco_renji`, folga de exatamente 6 mm) ganhava um z-fight NOVO de 0,11 m². Com 1 mm sobram só
  faces que já estavam quase coladas (menos de 1 mm, até 34 cm², peças orgânicas "meshy"). Por isso o `ChromeHall` da garagem
  (T-522) também passou de 6 mm para 1 mm (ele afundava esses frisos na garagem desde hoje cedo).
- **Disputas antigas nas peças** (mesma altura exata, cromo x pintura da peça: `rb_deco_renji`, `fb_wrap_lamps/tower` em cima,
  `deck_fan_renji`, `deck_torii_daichi`, frisos `fb_*`): agora também param de piscar, e o lado que não é cromo aparece (a mesma
  regra do teto). Não mexido no Blender.
- **Garagem, listras em zigue-zague no teto perto da cabine (vista de cima, folha T-522)**: era DEFEITO, não reflexo. A luz
  principal do estúdio (invisível, em (9, 12, 4)) fica meio metro acima e um metro atrás de um dos painéis de LED do teto; os
  raios para a frente do caminhão raspavam a borda de 12 cm do painel e o mapa de sombra desenhava faixas largas com degraus
  (no teto do baú, na cabine e no chão). Aparecia antes e depois da T-522; some na qualidade baixa (sem sombra); aumentar o
  `shadow_bias` não resolvia (não era acne). Correção: os painéis de LED do teto do galpão não fazem sombra
  (`GarageStage.no_panel_shadow`). Efeito colateral visível: a frente do caminhão (cabine) fica iluminada pela luz principal
  (antes ficava na sombra do painel). As faixas escuras de treliça no chão, vistas só com a câmera acima do teto, continuam.
- Ferramentas: `tools/capture_t526.sh` (prints da corrida com perfil de demonstração), auditoria acima; teste
  `-- --only=chrome_seat_t526`.

## 2026-11-30 · T-541 · Idade, regras por faixa, responsável e termos no jogo (decisões técnicas)
- **Onde**: na 1ª abertura, logo depois da tela de título e ANTES das boas-vindas/cadastro (vale para convidado, Google e
  quem já tinha perfil, uma vez): aviso de luzes (uma vez) -> mês e ano de nascimento -> regras da faixa -> menor de 13:
  bloqueio; 13 a 17: autorização do responsável ou "jogar sem autorização agora". Código: `scripts/account/legal/`
  (`AgeRules` puro, `LegalState` arquivo, `LegalGate` consultas, `LegalLinks`, `PlayClock`) e `scripts/ui/legal/`.
- **Arquivo próprio** `user://account/legal.json` (fora do save e do settings.cfg): faixa, mês/ano (menor de 13: só a faixa
  e a hora, para a correção de 24 h), origem (`declared` | `play_signal`), data, versão dos termos aceita; autorização
  (data, versão, escolhas, método `pin_device`, PIN só como hash SHA-256 com sal) e tempo de jogo por dia de menores (8 dias).
- **Mês do aniversário**: sem o dia, o aniversário conta a partir do MÊS SEGUINTE (a idade mais nova possível; protege o
  menor; um adulto espera no máximo um mês). A faixa é recalculada a cada abertura; mudou de faixa = a tela de regras volta
  uma vez (o adulto novo aceita os termos ali).
- **Tela de idade**: 12 teclas de mês + o ano digitado (4 números, teclado numérico), nada marcado, foco inicial no
  CONTINUAR (o anel de foco num mês pareceria uma escolha). Ano aceito: até 100 anos atrás e nunca no futuro.
- **Aceite dos termos**: na tela de regras do adulto ("Ao continuar você aceita...", teclas Termos de Uso, Privacidade,
  Compras que abrem o navegador). 13 a 17: quem aceita é o responsável na tela de autorização (versão guardada na
  autorização). Endereços em `game/data/legal/legal_links.json` (`base_url`, nomes, `-en` no inglês, `terms_version` = a
  `versao` de `docs/legal/dados.json`).
- **Sem autorização (13 a 17)**: Campanha, fretes e corrida rápida; online, compras e também a **criação de conta na
  nuvem** (convidado anônimo do Supabase e Google) ficam desligados até autorizar (menos dado de menor sem consentimento).
  A tela volta no lobby do online e na porta da loja quando ela estiver aberta (na beta a loja é "Em breve": nada a pedir).
- **Regras valem de verdade**: lobby (também `--auto-connect`), loja (`ShopEntry`, `ShopScreen.ask_real`, VIP
  "Assinar"), pacotes de gemas (`visible_packs(LegalGate.shop_age())`: o de R$ 250 aparece só para adulto). `compra_real`
  continua travado. A regra roda **no cliente** (modo conta do servidor desligado); quando o servidor de conta ligar, ele
  precisa guardar a faixa (regra P64): próximo passo.
- **Automações**: as regras não valem em execução sem tela (testes, `--server`, `--bot-client`, `tools/net_test.sh`) nem,
  SÓ na build de depuração, nos argumentos de captura (`--shot=`, `--screen=`, `--cinema`, `--no-welcome`, `--no-legal`...).
  Build pública (release, incluindo a demo): nenhum argumento pula a tela. Capturas: `-- --legal=lights|age|rules|block|
  guardian|pin|panel [--legal-age=AAAA-MM]` (estado de demonstração `user://account/demo/legal.json`).
- **Painel do responsável** (Opções > Conta, com PIN): online, compras (desligadas ou até R$ 100/mês), gasto do mês (preço de
  referência do catálogo), tempo de jogo hoje e 7 dias, trocar PIN, tirar a autorização. **Limite diário de tempo: não feito**
  (precisaria decidir o que acontece ao estourar: bloquear no meio da corrida? só no menu?).
- **Play Age Signals**: ponto de entrada pronto (`LegalGate.play_signal`, origem `play_signal`; com faixa a tela de idade
  some); falta o plugin Android (próximo passo).
- "Refazer a tela de idade (teste)" em Opções > Conta só existe na versão do Marco (`DevAccess`).
- **Regra (Marco, 2026-11-30): telas novas seguem a estrutura das telas do início** (título T-521, entrada T-456 e cadastro):
  pátio 3D do menu atrás de um véu escuro, placa de aço rebitada com título dourado, teclas do kit e a única ação em neon
  embaixo à direita, mesmas margens e fontes. Nada de janela genérica diferente. Conferência: `docs/capturas_t541/comparativo_t541.png`.

## 2026-12-01 · T-550 · Botão ENTRAR da tela de título (pedido do Marco: "visual igual os botão da campanha" e "mais no meio")
- ENTRAR / TOQUE PARA JOGAR deixou de ser o botão neon no canto direito (T-521): agora é a faixa pintada da CAMPANHA
  (`MenuBanner`, mesmo pano vinho com borda dourada, som e carimbo de confirmação, 0,3 s), 320x60, centrada embaixo do
  logo. Tocar em qualquer lugar da imagem continua entrando na hora. A tecla do Google segue no canto de baixo à direita.
- `TitleLayout.LOGO_BOTTOM_Y` 714 -> 730 (o limite agora vale para o meio da tela). Capturas em `docs/capturas_t550/`.
- Login: **sem mudança** (continua opcional, T-521). Obrigar o Google ou perguntar de novo depende do Marco.

## 2026-12-01 · T-551 · Vincular conta Google: retorno ao jogo e conta mostrada (pedido do Marco)
- Texto: "Ligar ao Google" virou **"Vincular conta Google"** (e "ligar/ligada" -> "vincular/vinculada" nos textos da conta).
- Ao terminar o login: a janela do jogo é trazida para a frente (PC; o Windows pode só piscar o ícone na barra) e abre
  o aviso **CONTA VINCULADA** com o nome (um lugar só: `Account.sign_in_google` -> `AccountLinked`).
- Tela de título com conta Google: no lugar da tecla, a placa **"Conta Google vinculada"** com lâmpada verde.
- Textos que prometiam guardar o progresso na conta foram corrigidos: **o progresso do jogo ainda fica só no aparelho**.
- **T-552 (aberta, depende do Marco)**: a tela do Google no PC mostra "Prosseguir para <ref>.supabase.co" porque o retorno
  do login passa pelo endereço do Supabase. Caminho documentado para trocar: domínio próprio no Supabase (pago) e depois
  verificação da marca no Google. Só preencher o nome no Google Cloud não deve bastar. Nada mudou.

## 2026-12-01 · T-553 · Marco escolheu "B": convidado é lembrado de vincular a cada abertura
- Convidado: uma vez por abertura, depois da tela de título, aviso **VINCULAR CONTA GOOGLE?** com **Depois**
  (`GoogleInvite`). Substitui o "pergunta só uma vez" da T-521; o login continua **não** obrigatório.
- Não aparece: conta já vinculada; 1ª abertura (a boas-vindas já pergunta); menor sem autorização do responsável;
  build sem a configuração do Supabase.
- Conta vinculada: placa verde "Conta Google vinculada" no **canto de baixo à esquerda** do título (PC e celular; sai do
  lado direito da T-551) e marcada em Opções > Conta, sem o botão de vincular. "Sair da conta Google" continua nas Opções.

## 2026-12-01 · T-554 · Login Google: "já vinculada" deixou de ser beco sem saída (Marco: "corrija isso")
- Na tela de título, ENTRAR ou o toque na imagem cancelavam o login que estava no navegador. Agora o título usa a mesma
  tela de espera do convite (só o **Cancelar** cancela).
- Resposta "já vinculada" ao vincular: (1) renova a sessão; se já não é convidado, o vínculo anterior valeu; (2) senão, a
  conta Google é de outro cadastro e o jogo **entra nessa conta** (o navegador abre de novo). **Muda a regra da T-456**
  ("continua como convidado"): nada se perde hoje porque o progresso é só do aparelho. Quando o progresso for para o
  servidor, juntar/escolher contas precisa de decisão.
- Corrigido: a porta de volta do navegador (47365/47366) é liberada na hora em que uma tentativa termina.

## 2026-12-01 · T-555 · Opções de teste só na versão do Marco (pedido do Marco)
- **Chuva, Mostrar FPS e Som do motor** saíram de Gráficos/Áudio para **Avançado > Testes de corrida**. A chuva do
  jogo vem do clima de cada fase.
- Para o jogador (demo e builds públicas) a aba **Avançado não existe**: sem câmera livre e sem "Ver o cadastro de novo
  (teste)"; valores de teste salvos são ignorados (`DevAccess`, regra da T-538).
- O APK completo de teste (debug, preset "Android") continua com tudo: não distribuir.

## 2026-12-01 · T-559 · Pacotes de jogador levam só o jogo (Marco: "não deixar nenhum código disponível no APK")
- `tests/`, `tools_dev/` e 2 cenas de ferramenta ficam fora dos 4 presets de jogador (o APK de 30/11 levava 503 arquivos
  de teste e 354 de ferramenta). Editor de rivais e gravação de vídeo já ficavam fora.
- Os scripts vão **compilados** (`script_export_mode=2`), sem texto nem comentários. **Isso não torna o código
  impossível de recuperar**: existem ferramentas que reconstroem scripts do Godot, e arte/som podem ser extraídos.
  Reforço possível (não feito): criptografar o pacote, que exige compilar os modelos de exportação e ainda deixa a
  chave dentro do programa.

## 2026-12-01 · T-565 · Exportação não converte mais os `.tres` para binário (defeito grave)
- **O que acontecia** (conferido no APK e no .exe da demo de 01/12): listas declaradas com valor inicial `[]` chegavam
  **vazias** em 462 de 650 arquivos de `data/` (zonas de peças, fases da demo, requisitos das fases 11 e 12, falas e
  gatilhos de voz, peças de fábrica, peças de rivais...). A demo se achava o jogo completo. Os testes rodam o projeto, não
  o pacote, e não pegavam. APKs anteriores não foram conferidos, mas saíram pelo mesmo caminho.
- **Correção:** `editor/export/convert_text_resources_to_binary=false`. Teste com o pacote corrigido: 0 diferenças.
- Efeito: os arquivos de **dados** vão em texto no pacote (números e configurações; **os scripts continuam compilados**).
- **Trava:** `tools/check_export_data.sh` compara todos os dados do pacote com o projeto; `export_apk_clean.sh` e
  `build_windows_installer.sh` recusam o pacote diferente. O script do AAB (T-561) também precisa chamá-la.


## 2026-12-01 · T-561 · AAB da demo para o teste fechado da Google Play (Marco: "pode preparar o AAB")
- Preset novo **"Android Demo AAB"** = "Android Demo" com Export Format AAB (mesma tag `demo`, pacote, SDKs 26/36, arm64,
  filtros sem `tests/`/`tools_dev/`, scripts compilados). Os presets de APK não mudaram. Teste `demo_edition_t519` (12).
- Gerar: `tools/export_aab_play.ps1` (janela do Marco; senha escondida, variáveis `GODOT_ANDROID_KEYSTORE_RELEASE_*` só no
  processo, conferida pelo `keytool -storepass:env` antes de exportar) → `tools/export_aab_play.sh` (cópia limpa do
  commit, Gradle sem daemon, trava dos dados da T-565: AAB diferente vira `.aab.recusado`) → `tools/check_aab.sh`
  (relatório `.txt`). Chave `D:\DEV\chaves-chrome-dynasty\chrome-dynasty-upload.jks`, apelido `chromedynasty`.
- Medido num AAB de teste (commit 1ebdcf0f, chave DESCARTÁVEL, fora de `builds/play`): 385,9 MB. O Godot 4.7.2 põe o
  jogo num **asset pack install-time** (`assetPackInstallTime`, 8.681 arquivos); o base fica com o motor e o Java.
  Download estimado pelo bundletool 1.16 (do cache do Gradle, nada instalado): **base 31,7 MB** (limite 500 MB),
  **asset pack ~349 MB** (limite 1,5 GB), **total 380,7 MB** (limite 4 GB). Cabe sem cortar nada. Acima de 200 MB a
  Play só mostra um aviso a quem baixa pelo 4G. O valor oficial aparece na Play Console ao enviar.
- Conferido no AAB: dados 650/650 iguais ao projeto; 0 arquivos de tests/, tools_dev/, editor de rivais, cinema; 0 `.gd`
  (706 `.gdc`); 0 `sb_secret_`; tag demo; `versionCode 1`, `0.1.0-demo`; não depurável; permissões INTERNET, VIBRATE,
  USE_BIOMETRIC e USE_FINGERPRINT (estas duas vêm da biblioteca de login do Google); plugin do Google no dex; biblioteca
  nativa alinhada em 16 KB; senha ausente do log, da cópia, do AAB e do cache do Gradle.
- Em release (`OS.is_debug_build()` falso): sem DevAccess (modo de teste, editor de rivais), LegalGate sempre vale, loja
  travada (na demo já é tudo desligado), sem medidor de desempenho, câmera livre e modo cinema.
- O AAB de teste NUNCA deve ir para a Play: o 1º envio define a chave de envio do app.

## 2026-12-01 · Anúncios com prêmio: direção do Marco (ainda não implementado)
- O jogo **vai ter** anúncios em vídeo, opcionais, para: (1) ganhar de volta valor perdido por carga estragada no fim da
  corrida; (2) recarregar combustível (Marco citou "2 vídeos"); (3) diminuir o tempo de conserto do caminhão.
- Outros usos: em aberto (podem ficar só estes três).
- Falta decidir: o que são os "2 vídeos" do combustível, quanto da carga volta, quanto tempo cada vídeo tira do
  conserto e os limites por dia.
- Hoje: só ganchos (`AdProvider`); `combustivel`, `reparo_tempo` e `ganchos_anuncio` desligados em `flags.tres`.
  O AAB `0.1.0-demo` (versionCode 1) não tem anúncios.
- **Resposta do Marco (combustível): opção A**: cada vídeo dá 1 corrida; pode assistir até 2.
- Sugestões do coordenador, **ainda sem confirmação**: os 2 vídeos são por dia; carga devolve metade do perdido
  (1 por corrida, até 3 por dia); conserto: 30 min por vídeo, até 2 por conserto.

## 2026-12-01 · T-569 · Textos legais aprovados; sem endereço nem documento
- Marco: o advogado concordou; responsável da empresa é o Marco; banco (Supabase) em São Paulo; **não colocar endereço**.
- Textos dizem "GameDev.M, empresa responsável pelo jogo" (sem CPF/CNPJ/endereço). A faixa MINUTA e o noindex saíram.
- Atenção (a conferir com o advogado antes de ligar compras): venda pela internet costuma exigir identificação com CNPJ e endereço.
  A Play Console também pede o endereço do desenvolvedor no cadastro.

## 2026-12-01 · T-571 / T-572 · Decisões da auditoria de rede (T-568) aceitas pelo Marco
- Marco: "aceito, faz o recomendado" (itens 1 a 5 da auditoria): (1) **demo sem Multiplayer** até haver DTLS e servidor público
  (feito, T-572); (2) botão **Excluir conta** antes do envio para análise (T-542); (3) **tirar o código de jogador** da lista da
  sala e do log (feito, T-571); (4) **apagar de verdade** depois dos 7 dias com rotina automática; (5) "IDs de usuário"
  **obrigatório** no formulário de Segurança dos dados.
- Com isso, na demo "criptografado em trânsito" passa a valer só para HTTPS (login e Supabase). DTLS fica para antes do online público.

## 2026-12-01 · T-542 · Excluir conta no jogo, rotina de 7 dias e créditos (Marco: "faz o recomendado", T-568)
- **No jogo:** Opções > Conta > EXCLUIR CONTA (tampa de segurança + aviso de perigo), só para convidado com sessão ou Google.
  Chama `request_account_deletion('app')` por HTTPS com o token do jogador. Depois: "PEDIDO REGISTRADO" com a data, DESISTIR
  (`cancel_account_deletion`) ou SAIR DA CONTA (encerra a sessão neste aparelho). "Apagar também o progresso deste aparelho"
  vem **desligado**; ligado, pede mais uma confirmação. O **registro de idade (legal.json) nunca é apagado**.
- Depois de sair, o jogo **não cria conta convidado sozinho** de novo nem lembra de vincular o Google (`AccountState.no_cloud`);
  volta a ter conta só se o jogador vincular o Google.
- **Convidado não consegue desistir depois de sair** (a conta anônima não tem senha nem e-mail). O aviso diz isso e oferece
  DESISTIR na hora. Google: entra de novo e usa "Desistir da exclusão" em Opções > Conta.
- **Código de amigo** à vista em Opções > Conta (lido do próprio perfil no Supabase pela RLS).
- Sem internet: mostra a página "Excluir conta" e o e-mail de contato (`data/legal/legal_links.json`, `contact_email`).
- **Rotina no banco:** `docs/conta/migracoes/003_apagar_contas_7_dias.sql` (pg_cron **de hora em hora**, não 1 vez por dia:
  com 1 por dia a conta poderia passar de 7 dias, e a política promete "até 7"). Apaga entre 6 dias e 23 h e 7 dias depois do
  pedido. Alternativa sem pg_cron: `docs/conta/roteiro_exclusao_manual.sql`. **Ainda não aplicada no Supabase** (Marco).
- **Servidor de corrida (modo sem conta):** `-- --delete-profile=CODIGO` apaga o JSON do perfil e as cópias de migração; só pela
  linha de comando, com o serviço parado (`server/README.md`, seção 6).
- **Créditos e licenças** dentro do jogo: Opções > Conta > Idade e termos > Créditos e licenças. Texto de
  `game/data/legal/credits.json`, gerado por `tools/build_legal_pages.py` junto com `creditos.html` e `THIRD_PARTY_NOTICES.txt`.
  (O plano antigo em `TERMOS_LEGAIS.md` falava em "Opções > Sobre"; não criei aba nova.)

## 2026-12-02 · T-584 · Fretes e música na demo

- T-584 (2026-12-02): na demo, o mercado de fretes esconde rota de frete sem arquivo de música (`EditionDef.freight_needs_music`, ligada só em `data/edition/demo.tres`); o jogo completo mostra todas. Hoje as 10 rotas têm música, nenhuma escondida.

## 2026-12-03 · T-592 · Garagem no celular: botão de ação fixo

- T-592 (2026-12-03): na garagem, os botões de ação da ficha (USAR/COMPRAR/INSTALAR/REMOVER/VENDER/REPARAR) ficam numa barra fixa embaixo da ficha (`GarageActionBar`, nó `SheetFoot`), igual ao ACEITAR do mercado de fretes; a ficha técnica rola por cima. A lista de encaixes da Decoração abre no lugar dos cartões. `ScrollMoreHint` mostra sombra + seta âmbar quando uma lista continua.

## 2026-12-03 · T-594 · Ultrapassagem sem atraso

- T-594 (2026-12-03, pedido do Marco "retira o delay de quando faz ultrapassagem"): a "pausa dramática" (T-308/T-321) não
  congela nem deixa a corrida em câmera lenta. Antes, ao passar o rival/chefe da rota (ou passar muito rente num carro), a
  cena segurava os ticks 0,2 s e rodava a 30% por mais 0,35 s: 0,53 s de corrida a menos no relógio, toda vez. Ficaram só o
  "soco" da câmera (FOV 7° menor) e o clarão branco nas bordas, mais curtos (0,12 s cheio + 0,45 s sumindo), no mesmo quadro
  da ultrapassagem. Regras iguais: a ultrapassagem conta para a Fama, o combo ganha +5 do chefe, recarga de 6 s do efeito.
  Simulação e servidor não mudaram. A opção Opções > Gráficos > "Pausa dramática" passa a ligar/desligar só esse efeito.
  O congelamento de 75 ms nas batidas fortes (T-219, `hitstop_ms`) continua: é de batida, não de ultrapassagem.

## 2026-12-03 · T-595 · Logo da GDM na abertura e nas telas

- T-595 (2026-12-03): ordem da abertura = splash do motor (nome do jogo) → tela do logo GDM (CompanySplash, ~2,1 s, pulável, 1 vez por abertura, cobre o carregamento) → carregamento → título → idade/termos → boas-vindas; logo pequeno (BrandLogo) no carregamento, título, idade/termos, boas-vindas e no topo de Créditos e licenças; arquivo game/assets/ui/brand/gdm_logo.png gerado por tools_dev/make_gdm_logo_t595.gd a partir de docs/conta/Logo Empresa.jpg.

## 2026-12-04 · T-604 · Corrida intensa e chefes com personalidade (PROMPT 32 Parte 2), parte da simulação

- Aprovação do Marco (2026-12-04): as 17 perguntas de `docs/CORRIDA_E_CHEFES.md` como recomendado (2 = b, 7 = a + b), com
  o caminhão de cada chefe MANTIDO (o que aparece na tela; a física passa a seguir esse modelo), textos e vozes novas
  juntos, e a curva dos chefes: N1 um pouco mais fácil que N2, Renji e Daichi só N1 e difíceis, Daichi o mais difícil.
- Tudo atrás de 4 interruptores DESLIGADOS (`flags.tres`): `ritmo_disputa`, `rivais_adaptativos`, `chefes_personalidade`,
  `dificuldade_ajustavel`. Desligados, a corrida é a de antes bit a bit (conferido: f06 semente 7001 = 428,7 m / 200,5 s,
  igual à T-601). `corrida_cinematica` e `corrida_intensa` (efeitos e tipos de ultrapassagem) ganham interruptor quando
  forem feitos.
- Estados de disputa (Cruzeiro, Perseguir, Vácuo, Atacar, Defender, Recuperar, Bloquear) só DECIDEM: pedal até 100% do
  caminhão DELE, tolerância de curva até +8%, faixa, seta, Passing, buzina. Nunca mexem no caminhão, no limitador nem na
  aderência. Perseguir pela posição na corrida com teto de tempo (`persistence_s`); ver o jogador só até 250 m à frente e
  60 m atrás, sempre do tick anterior (teste prova que o comando do jogador no mesmo tick não muda a decisão).
- Atacar sempre com seta antes (0,5 s). Defender = "um movimento por aproximação" (regra das corridas de verdade):
  1 movimento no N1 e nos rivais comuns, 2 no N2 do Daigo, no Renji e no Daichi; só com o jogador
  chegando (mais rápido ou a 12 m) e com o nariz dele atrás da minha traseira. Sem essa regra o bot-jogador nunca passava.
- Assistência numérica: ZERO (telemetria `assist_s` = 0 em todas as corridas medidas).
- Chefe (`chefes_personalidade`): corre com o corpo do modelo do nível (Ren = Canter 7 m), as peças decorativas pesam o
  que as do jogador pesam (o N2 não carrega mais 1,5 t), motor = o do jogador + `boss_power_diff` da dificuldade
  (−4/0/+4/+6%) + `power_add` do perfil por nível; com a Oficina ligada, o nível do `RivalPerf` (fórmula do PROMPT 31
  intacta). Atributos fixos do perfil (velocidade final, aderência, chuva, dano, freio, escape, vácuo que gera).
  O antigo `BossTuning.power_bonus` (+4/10/16%) compensava as peças pesadas; com peso igual, sairia forte demais.
- Online: só os bots do servidor ganham cérebro (interruptor do servidor); o modelo do jogador só observa humanos; nada se
  aplica entre humanos. Protocolo continua 39 (o cliente já recebe seta/Passing/posição dos bots).
- Dificuldade "Chefão" existe na tabela (`DisputeRules`, índice 3), mas a opção na tela ainda não (fica para a UI).
- Motor menor que o do jogador (Takeshi −14/−8%, Ren −10/−4%, N1 de Daigo/Reika/Miyuki) vale de verdade: o
  `BossSetup.engine` antigo só somava bônus positivo; o `boss_truck` aplica o bônus depois (−30% a +30%).
- A chuva NÃO entra em `scripts/sim/` (regra da T-380, `test_campaign_t380`): a fraqueza da Reika Nakamura na chuva é
  aderência fixa do caminhão dela montada fora da simulação (`RaceAISetup.boss_truck(..., rain)`), não decisão do cérebro.
- Curva medida (detalhes em `docs/CORRIDA_RESULTADO.md`): Daichi é o mais difícil nas duas medições (bot forte e 7
  estilos); para isso o caminhão dele ganhou aderência ×1,03 (sem ela o bot forte vencia 67%). N2 > N1 vale para Daigo,
  Takeshi e Ren nos 7 estilos; Reika Nakamura e Miyuki ainda não (ajuste depois do teste do Marco).
- Meta "nenhum trecho de mais de 40 s sem disputa" NÃO atingida só com os estados (109 → 80 s com o bot forte). A saída
  aprovada (pergunta 3, trânsito fixo por trecho na rota) fica para a etapa 3.

## Nomes dos 3 rivais comuns (T-614, Marco 2026-12-05)

- Um jovem, uma mulher e um homem mais velho. O nome antigo vira apelido, como nos chefes:
  Sakura Tachibana "Trovão Rosa" (mulher, ~30), Tetsuji Tatsumi "Dragão de Aço" (mais velho, ~58) e
  Hikaru Tsukishima "Lua Cromada" (jovem, ~20). Prompts das imagens ajustados em docs/IMAGENS_RIVAIS.md.
- No jogo (T-615): nome em cima, apelido embaixo (RivalDef.title_key, como nos chefes). "Ryūzaki" trocado por Tatsumi
  (o teste de nomes antigos proíbe "Ryū"). Imagens: uma por rival, sem expressões (18 créditos). As vozes de hoje
  (yankii_m35 e reigi_m30) são de 35 e 30 anos e não batem com as idades novas de Tetsuji e Hikaru.
- T-616: vozes trocadas pelas do banco, sem gastar créditos: Tetsuji → `oyaji_m60` (veterano, 60 anos) e
  Hikaru → `rookie_m18` (novato, 18 anos; fala de calouro, mais esquentado que o Hikaru "educado" do prompt).
  Antes, o Dragão usava a mesma voz padrão do jogador (`yankii_m35`).
- T-617: rival comum com foto também ganha a foto grande na abertura (antes só os chefes; `DuelIntro`). Retratos sem fundo e
  no mesmo enquadramento 512×640 dos chefes (pedido do Marco); a etiqueta em cima da faixa mostra o apelido (sem "CHEFE").
- T-619 (Marco 2026-12-05): "já tem muito dragão". O rival comum `rival_urban` / `dragao_aco` passa a ser Tetsuji Tatsumi
  "Oni de Aço" (en "Steel Oni"), kanji 鉄鬼, caminhão Tekki-maru (Tetsuryū-maru fica só do chefe Takeshi Mori). Os ids
  internos continuam `dragao_aco`/`rival_urban`. Lua Cromada fica. T-618: rosto inteiro na moldura pequena
  (`CharacterPortrait.FACE`, recorte por retrato).
