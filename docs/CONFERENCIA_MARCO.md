# Conferência do Marco

Lista única do que falta você conferir e aprovar. Data: 2026-11-04.

Tudo aqui é **proposta**: o preço e o peso foram escolhidos por mim dentro das faixas do documento de referência
de peças (`docs/REFERENCIA_PECAS.md`, seção 18). Você pode aceitar ou mudar. Nada disto foi aprovado ainda.

---

## T-630 · A CONFERIR (PC e celular)

Tutorial guiado do Oyassan. Para ver do começo: **Opções > Controles > REVER O TUTORIAL** (ou uma carreira nova).
Save antigo com corridas feitas NÃO mostra sozinho (de propósito): use o botão.

1. **Corrida**: entre numa corrida. Uma caixa pequena do Oyassan aparece no canto (nunca em cima do caminhão,
   das faixas ou dos botões) com 4 dicas: acelerar e frear, trocar de faixa, vácuo e pedir passagem (aparece quando
   você pega o vácuo), dano (na 1ª batida). Embaixo da fala vêm as teclas do SEU aparelho (teclado: W/S, A/D, ESPAÇO;
   controle: botões do controle; celular: anel dourado no botão da tela). Clique/toque na caixa para passar; Esc
   abre a pausa, que tem **PULAR DICAS**. Confira: dá para dirigir normalmente com a caixa aberta.
2. **Resultado**: depois da corrida, tela escura com um buraco no recibo, depois nos danos, depois no CONTINUAR.
   PRÓXIMA / PULAR; Esc ou Voltar do Android = PULAR.
3. **Menu**: volta ao menu: aponta CAMPANHA e FRETES (3 falas).
4. **Garagem**: na 1ª visita: MODELO, DECORAÇÃO, Pintura e, por fim, aponta a aba MECÂNICA.
5. **Mecânica**: tocando na aba MECÂNICA: Motor, Turbo, Escape e aba REPARO.
6. Leia as **19 falas** (estão em `docs/AUDIO_MECANICO.md`, seção T-630) e diga o que mudar. Se aprovar, gere as
   vozes no ElevenLabs com os nomes da tabela; sem arquivo a fala só aparece escrita.
7. No celular (2400x1080): veja se a caixa da corrida fica legível e se não tapa nada.

Folha lado a lado (tela do início × caixas do tutorial): `docs/capturas_t630/comparativo_t630.png`.

---

## T-621 · A CONFERIR (PC)

Os 6 interruptores da corrida agora vêm **LIGADOS** de fábrica (`flags.tres`). Se você já mexeu neles em Opções >
Avançado, a escolha salva no seu PC vale mais que a de fábrica: confira que os 6 estão ligados lá.

1. Abra o projeto `game/` no Godot e rode com F5.
2. Opções > Controles > "Dificuldade dos rivais": deixe **Normal**.
3. Campanha > fase 1 (Daigo). Na largada, o chefe **não bate mais na ilha do pedágio** (antes, no Difícil, ele cruzava a
   ilha apertando você e ficava para trás logo no começo).
4. No meio da fase aparecem **grupos fixos de carros lentos** (um carro na faixa da esquerda, um ônibus no meio um pouco à
   frente e outro carro na direita mais à frente: uma "escada"). Eles aparecem sempre nos mesmos lugares da rota, não trocam
   de faixa e não saem da frente com a buzina. Use para passar o chefe (ou para ele te alcançar).
5. Repita a fase 1 no **Fácil** e no **Difícil**:
   - Fácil: o chefe briga com menos força (tira o pé antes, fecha a porta no máximo 1 vez por aproximação);
   - Difícil: ele aperta mais, mas agora vai **uma faixa por vez**.
   Diga se a diferença entre os três dá para sentir.
6. Online (se quiser): crie uma sala com 1 bot. A faixa "Ultrapassagem limpa / rente / forçada" agora aparece também no
   online, e os grupos fixos aparecem iguais para todos.
7. Me diga: (a) os grupos de carros ajudam ou atrapalham a disputa? (b) a ordem dos chefes (fase 1 mais fácil, Daichi o
   mais difícil) bate com o que você sente? (c) o Fácil está fácil o bastante?

Se algo der errado: em Opções > Avançado, desligue um interruptor por vez e me diga qual resolveu.

---

## T-604 · A CONFERIR (PC)

1. Abra o projeto `game/` no Godot e rode com F5 (build de teste: a aba Avançado só aparece assim).
2. Opções > Avançado > "Economia nova (teste)": ligue **Corrida intensa: rivais lutam até o fim**, **Rivais aprendem o seu
   jeito de correr**, **Chefes com personalidade e o caminhão que aparece na tela** e **Dificuldade dos rivais vale para
   todos**. (Ou rode com `-- --eco=ritmo_disputa,rivais_adaptativos,chefes_personalidade,dificuldade_ajustavel`.)
   A dificuldade continua em Opções > Controles > "Dificuldade dos chefes" (Fácil / Normal / Difícil).
3. Campanha > fase 1 (Daigo). No painel Output aparece `CHEFE_T604 boss_kanto_02 nivel=1 massa=... pecas_kg=...`.
4. O que deve acontecer na pista:
   - chegando por trás dele, o Daigo **fecha a porta uma vez** (entra na sua faixa); troque de faixa de novo e passe;
   - quando ele está atrás, ele **cola no seu vácuo**, dá **seta antes** de sair para atacar e, se você passar, ele
     **tenta voltar** (Recuperar) em vez de sumir;
   - se você abrir muita vantagem jogando bem, ele não é puxado de volta: a vitória é sua;
   - fase 4 (Ren): o Canter pequeno troca de faixa sozinho e contorna bem, mas erra quando você cola atrás e sai voando
     num encostão.
5. Desligue os interruptores e jogue a mesma fase: deve ser a corrida de antes.
### T-606 (etapa 2, parte feita) · A CONFERIR (PC)

1. Mesmos passos 1 e 2 acima (os 4 interruptores ligados). As falas novas só existem com **Corrida intensa: rivais lutam
   até o fim** ligado; as de "percebi o seu jeito" precisam também de **Rivais aprendem o seu jeito de correr**.
2. Campanha > fase 1 (Daigo), com o som ligado. O que você pode OUVIR (voz do Daigo, sotaque de Osaka; nem sempre: cada
   fala tem uma chance, o rival espera 8 s entre falas e só uma fala toca por vez):
   - quando ele fecha a porta na sua frente: "Koko wa tsūkōdome ya!" (Aqui tá fechado!) ou "Tobira wa shimeta de, zannen!";
   - quando você abre mais de 40 m na frente dele: "Nigasahen de, matan kai!" (Não vai fugir, espera aí!);
   - quando ele te alcança de novo depois de ficar longe: "Hora, oitsuita de!" (Viu? Te alcancei!);
   - buzine várias vezes colado nele: "Sonna kurakushon, kikahen wa!" (Essa buzina não me assusta!);
   - passe sempre pela esquerda: "Mata hidari ka? Yometoru de!" (De novo pela esquerda? Já saquei!).
   Cada chefe tem a sua fala de assinatura: Reika Nakamura some do retrovisor, Takeshi encosta pesado, Ren arrisca na
   curva, Miyuki pune o seu erro, Renji avisa que te leu, Daichi muda de fase aos 60% da corrida (fase 12).
3. Para ouvir as 64 falas novas sem correr: pasta `game/assets/audio/voices/chefe_01` … `chefe_07`, arquivos com
   `chase`, `contact`, `sign`, `horn` ou `adapt` no nome (duplo clique abre no reprodutor do Windows). Texto, tradução e
   tom de cada uma: `docs/AUDIO_VOZES.md` (seção de cada chefe). Diga se alguma soa errada, alta ou baixa demais
   (as mais longas: Daigo horn_1, Ren chase_2 e sign_2, Daichi sign_2; Daichi sign_2 ficou um pouco mais baixa).
4. Fácil: Opções > Controles > "Dificuldade dos chefes" > Fácil. O motor do chefe ficou 5% abaixo do seu (era 4%): na
   pista quase não se nota (ver a medição em `docs/CORRIDA_RESULTADO.md`, Etapa 2).
5. Fretes: o rival comum agora carrega peças pesando o mesmo que as suas (não aparece na tela; está nos números).
6. Desligue os interruptores: nenhuma dessas falas toca e a corrida é a de antes.
7. Japonês das 64 falas: pendente de revisão de nativo (`docs/REVISAO_JAPONES.md`).

### T-606 (etapa 2, resto: telas, efeitos e ultrapassagens) · A CONFERIR (PC)

1. Rode com F5. Opções > Avançado > "Economia nova (teste)": ligue os 4 de antes e também **Corrida cinematográfica** e
   **Ultrapassagens com peso** (ou `-- --eco=ritmo_disputa,rivais_adaptativos,chefes_personalidade,dificuldade_ajustavel,corrida_cinematica,corrida_intensa`).
2. **Abertura do duelo** (Campanha > fase 1): acima da faixa do jogador aparece o quadro **ESTILO DO CHEFE** com o nome
   do estilo do Daigo, 3 barras (aceleração, curva, peso) e a dica de como vencer. Print: `docs/corrida/t606/`.
3. **Diário**: nova página dos chefes, na ordem da Campanha. Chefe ainda não vencido mostra só a dica; vencido ganha o
   carimbo VENCIDO, a assinatura dele e "Como vencer".
4. **Dificuldade dos rivais** (Opções > Controles; também na Corrida Rápida e no briefing da Campanha): Fácil, Normal,
   Difícil e **Chefão**. O Chefão fica apagado (passe o mouse: diz por quê) até você zerar a Campanha.
5. **Editor de rivais** (Criador): abra a ficha de um rival, role até **COMPORTAMENTO**. Mude agressividade, defesa de
   faixa etc. (o que fica igual ao perfil não é gravado), escolha uma fase e clique **▶ Testar**: em poucos segundos sai
   um gráfico de 60 s (linha amarela = distância; risquinhos rosa = o que o rival fez) e a lista dos eventos.
6. **Corrida cinematográfica** (só imagem e som; a corrida é a mesma, testado bit a bit):
   - a câmera abre um pouco (+3°) quando você entra no vácuo e quando termina uma ultrapassagem; na contagem ela se aproxima;
   - colado atrás de outro caminhão o vento sobe;
   - passada rente (menos de 0,9 m) contra caminhão: vibração (celular), um "whoosh" e o som fica lento por 0,6 s
     (no máximo 1 vez a cada 20 s, nunca logo depois de você bater nem trocando de faixa);
   - entrando no túnel a tela escurece um instante; na chuva o raio ilumina o rival se ele estiver a menos de 40 m;
   - chegada com menos de 0,3 s de diferença: **PHOTO-FINISH** com a foto da chegada no canto da tela de resultado.
   - Opções > Gráficos > Conforto: **Reduzir efeitos** liga tudo de uma vez (sem linhas de velocidade, vibração, faíscas
     e pausa dramática; tremor, clarões e efeitos da interface reduzidos). Desligar volta cada chave ao padrão.
   - T-612: o "whoosh" agora é um som próprio (`pass_whoosh`, ElevenLabs). Se estiver alto, baixo ou feio, me diga;
     as outras 2 versões geradas estão em `docs/corrida/t612/` (v2 e v3) para você ouvir e escolher.
7. **Ultrapassagens com peso**: ao passar um caminhão aparece a faixa **ULTRAPASSAGEM LIMPA** (mais de 1,5 m de folga),
   **APERTADA** (menos de 0,9 m sem encostar: vale +2 no combo) ou **FORÇADA · −CARGA** (encostou: vale −2 e custa 1% de
   carga a quem passou). Passar na faixa do lado, no centro dela, dá 1,08 m: é "normal" e não mostra faixa. Arco no canto
   do retrovisor: **vermelho** quando alguém fica colado atrás (menos de 15 m, mais de 1,5 s), **laranja** quando você está
   colado em alguém; ícone de **vento** ao lado do velocímetro no vácuo (e a câmera abre 2°). Print: `docs/corrida/t606/hud_pressao_vacuo.png`
   (arcos e ícone acesos à força para a foto).
8. **Vitrine** (cenas de trailer, só no PC): `godot --headless --path game -s res://tools_dev/showcase_t606.gd` procura os
   momentos em corridas reais e grava os roteiros `tools/cinema/shots/s0N_*.json` (tabela: `docs/corrida/t606/vitrine/momentos.csv`).
   Gravar o vídeo: `python tools/cinema/record.py tools/cinema/shots/s03_batida_chefe.json` (o mesmo do trailer).
9. Desligue os interruptores: nada disso aparece e a corrida é a de antes.
10. **Replay de 8 s** na tela de resultado (T-611, com **Corrida cinematográfica** ligado): jogue uma corrida até o fim
    (Corrida Rápida serve). Quando a tela de resultado aparece, atrás do painel, do lado esquerdo, o jogo repete o
    **melhor momento** da sua corrida com os caminhões e os carros onde estavam: os 6 s antes e os 2 s depois. No
    momento em si fica em **câmera lenta** (0,35×) e no canto de baixo aparece **REPLAY · CÂMERA LENTA**; fora dele,
    **REPLAY**. Repete sem parar até você clicar CONTINUAR (não precisa esperar nem pular nada).
    - Qual é o melhor momento: photo-finish (chegada com menos de 0,3 s) > a sua ultrapassagem apertada > o encostão
      mais forte > a sua ultrapassagem > o rival passando você > batida no trânsito > a sua chegada. Empate: o mais recente.
    - Corrida sem nada disso: repete a sua chegada.
    - Print: `docs/corrida/t606/replay.png` (o rival passando rente, em câmera lenta).
    - Diga se gostou de: a câmera (de frente, de lado, baixa, como a do resultado), a velocidade da câmera lenta, repetir
      sem parar e a ordem dos momentos. Tudo isso é número fácil de mudar.


## T-541 · idade, regras, responsável, termos e aviso de luzes (2026-11-30) — A CONFERIR (PC e celular)
- Folha para olhar primeiro: `docs/capturas_t541/comparativo_t541.png` (a tela de título e a de entrada ao lado de cada
  tela nova, PC 16:9 e celular 20:9). Prints soltos na mesma pasta (`_en` = inglês).
- Como testar no PC (sua versão de teste): abra o jogo, ENTRAR. Aparece o **aviso de luzes** (ENTENDI) e depois **ANTES
  DE COMEÇAR**: toque num mês, digite o ano, CONTINUAR. Adulto: **SUAS REGRAS NO JOGO** com "Ao continuar você aceita..."
  e as teclas Termos de Uso / Privacidade / Compras (abrem o navegador). Depois segue a entrada de sempre.
- Para ver de novo (só na sua versão): Opções > Conta > "Idade e termos" > **Refazer a tela de idade (teste)** e volte ao
  menu inicial (ou feche e abra o jogo). Teste também: um ano de menor (ex.: 2012) -> AUTORIZAÇÃO DO RESPONSÁVEL (ligue a
  declaração, PIN 4 números duas vezes, AUTORIZAR) ou JOGAR SEM AUTORIZAÇÃO AGORA (o MULTIPLAYER mostra o aviso e "Pedir
  autorização"); um ano de criança (ex.: 2016) -> QUASE LÁ com FECHAR O JOGO (o perfil não é apagado; "Corrigir a data"
  só nas primeiras 24 h). Painel do responsável: Opções > Conta > Painel do responsável (pede o PIN).
- Na versão pública (release) e na demo a tela não pode ser pulada; nos testes e no servidor ela não aparece.
- Decida: (1) limite diário de tempo de jogo (não feito: o que fazer ao estourar?); (2) criança bloqueada que fizer 13
  anos: hoje só pelo suporte ou reinstalando (não guardamos o mês/ano dela); aceitável?; (3) passar ao advogado as frases
  mudadas em `docs/legal/*/responsavel.md` e `privacidade.md` (lista no LOG da T-541).

## T-537 a T-539 · demo, compras no PC, modo de teste só seu (2026-11-30) — A CONFERIR

- [ ] No seu APK de teste ou no Godot: Opções > Avançado continua com **modo de teste**, interruptores e Modo Criador.
- [ ] Na versão pública (próximo `.exe` de lançamento) e na demo: Opções > Avançado mostra só a câmera livre.
- [ ] Site: "Ranked, guildas e bate-papo: em breve" e compras no celular e no PC.
- [ ] Leia `docs/PUBLICACAO_E_PAGAMENTOS.md` e responda: caminho A, B ou C; vender só no Brasil ou em vários países.
- Atenção: APK de **depuração** entregue a outras pessoas leva o modo de teste junto.

## T-530 a T-535 · site, distribuição, políticas e termos (2026-11-30) — A CONFERIR

**URGENTE (até 01/12):** se a sua conta de desenvolvedor Google vende (ou recebeu convite no e-mail / Play Console /
Payments Center) para o Japão, conclua a autorização, senão os pagamentos são retidos (`docs/POLITICAS_PLAY_2026-10.md`).

- [ ] Abra o `index.html` do site: botões "Baixar para PC" e "Android na Google Play", seção BAIXAR (links ainda
      "Em breve"), "Ranked e ELO: em breve", aviso de VIP e os links de termos no rodapé.
- [ ] Preencha `docs/legal/dados.json` (nome, CPF/CNPJ, endereço, e-mail de suporte, região do Supabase, empresa do
      servidor, data) e leve `docs/legal/` ao advogado, começando por `CHECKLIST_ADVOGADO.md`.
- [ ] Siga `docs/DISTRIBUICAO.md`: repositório privado, repositório de downloads, Inno Setup, Play Console.

Decisões que faltam: (1) instalar o Inno Setup? (2) o PC publica o jogo completo ou a demo? (3) esconder o **modo de
teste** (dinheiro infinito) na versão pública? (4) pessoa física ou MEI nos termos e na Play?

## T-527 · trailers e fotos do site com a garagem nova (2026-11-30) — A CONFERIR (PC)

Os trailers (75 s, 15 s e vertical, PT e EN), o pôster, os clipes de pista e as fotos dos chefes foram regravados com o
teto do baú corrigido e o letreiro **CHROME DYNASTY GARAGE**. Mesmo roteiro aprovado na T-515. Nada foi publicado.

- [ ] Abra `site/chrome-dynasty-site-v3/chrome-dynasty-site/index.html` com dois cliques e aperte o play do trailer (PT e EN,
      75 s, 15 s e vertical). Na garagem o letreiro é o novo e o teto do baú está liso.

## T-526 · teto do baú corrigido também na corrida (2026-11-30) — A CONFERIR (PC)

O mesmo defeito da T-522 (placa de aço e contorno cromado na mesma altura, triângulos brancos que mudavam com a câmera)
agora está corrigido na corrida, no menu e nas outras telas. Comparação pronta: `docs/capturas_t526/folha_t526.png`
(antes à esquerda, depois à direita: câmera alta, cinema, olhar para trás, teto de dia e de noite, celular, para-choque).
Na garagem também saíram as listras em zigue-zague do teto perto da cabine (era a sombra de um painel de LED do teto, não
reflexo): `docs/capturas_t526/folha_garagem_t526.png`.

- [ ] PC: abra o jogo, CORRIDA RÁPIDA com um caminhão-baú. Durante a corrida, aperte a tecla da câmera até a câmera ALTA e
      depois a CINEMA: o teto do baú fica liso (de noite escuro, de dia azulado do céu) com a borda cromada; sem triângulo
      branco que aparece e some.
- [ ] Segure o OLHAR PARA TRÁS: o teto da sua cabine e do baú, vistos de frente, sem pisca.
- [ ] GARAGEM, botão TETO (câmera de cima): sem listras no teto do baú perto da cabine. A cabine agora fica mais clara
      (a luz principal chega nela; antes ficava na sombra do painel).
Pergunta: de noite, de longe, o teto antes parecia todo cromado (branco-rosado) em muitos ângulos; agora é aço escuro com
contorno cromado (como foi desenhado e como ficou na garagem). Prefere assim, ou quer o teto TODO cromado? (é trocar uma linha;
valeria para corrida e garagem).

## T-525 · nome correto no letreiro da garagem (2026-11-30) — A CONFERIR (PC)

O letreiro rosa no fundo do galpão agora diz **CHROME DYNASTY GARAGE** (antes: KAIDO GARAGE). Comparação:
`docs/capturas_t525/folha_t525.png`.
- [ ] PC: abra o jogo, vá em GARAGEM, clique em FRENTE e depois gire a câmera para olhar o fundo do galpão (arraste com
      o mouse): o letreiro aparece inteiro, sem pilar cortando as letras.
Pergunta: prefere em uma linha (como está) ou "CHROME DYNASTY" em cima e "GARAGE" embaixo?

## T-522 · teto do caminhão-baú "colado" na garagem (2026-11-30) — APROVADO pelo Marco em 2026-11-30 ("o reflexo ficou muito bom"; de acordo com trailers novos e aplicar no site)

O que era: o teto do baú tinha duas peças na mesma altura exata (uma placa de aço e o contorno cromado). O computador não
sabia qual desenhar por cima e misturava as duas em triângulos brancos e cinza, que mudavam quando a câmera mexia. Agora,
na garagem, a placa de aço fica sempre por cima, com o contorno cromado em volta, e o cromo virado para cima reflete o
galpão de verdade (as luzes do teto passam por ele quando a câmera gira). Corrida e menu não mudaram.
Comparação pronta: abra `docs/capturas_t522/folha_t522.png` (antes à esquerda, depois à direita).

- [ ] PC: abra o jogo, vá em GARAGEM. Em MODELO, escolha a carga **Baú longo** (ou outro baú). Clique em GIRAR e mexa a câmera
      com o mouse (arraste) e a rodinha. O teto do baú fica cinza-aço liso com borda cromada, sem triângulos brancos e sem
      mancha que "segue" a câmera.
- [ ] Clique em TETO (câmera de cima): mesmo teto liso, sem pisca.
- [ ] Ligue o botão NOITE/DIA (prévia de dia): o teto continua liso.
- [ ] Site: dê dois cliques em `site/chrome-dynasty-site-v3/chrome-dynasty-site/index.html` e vá até a Garagem: o vídeo
      da montagem (laço e o inteiro) já é o novo. Para pôr na internet, envie a pasta do site de novo do mesmo jeito que
      você publicou na Vercel.
Pergunta: (a) gostou do teto de aço com contorno cromado? (b) o modelo do baú é o mesmo na corrida, então o defeito também está
lá (a câmera da corrida quase não mostra o teto; não fiz captura disso). Quer que eu corrija na corrida também? (é a mesma
correção; não fiz porque a tarefa pedia não mexer na corrida)

## T-519 · APK completo e APK DEMO (2026-11-27) — A CONFERIR NO CELULAR

Guia completo: `docs/APK_T519.md` (caminhos, tamanhos, instalação e roteiro).
1. Instale o **completo** (`builds/chrome-dynasty-completo-2026-11-27.apk`): menu sem aviso de demo, 12 fases, login Google.
2. Instale a **demo** por cima (`builds/chrome-dynasty-demo-2026-11-27.apk`): "Demo: chefes 1 a 4" no título e no menu,
   "Versão 0.1.0-demo", fases 5 a 12 com cadeado "No jogo completo", "Fim da demo" depois de vencer o Ren (chefe 4).
3. Reinstale o completo: o progresso continua igual.
Perguntas: (a) o texto do aviso e da caixa "Fim da demo" está bom? (b) a demo deve ter online com os amigos (precisa do
servidor novo, protocolo 38) ou ficar só offline? (c) quer a demo instalável AO LADO do completo (outro pacote + outro Client
ID Android no Google Cloud, save separado)?

## T-520 · Login com Google: conferência (2026-11-27)

Veja `docs/AUDITORIA_LOGIN_GOOGLE_T520.md` (seções 5 e 6). Pergunta: depois do teste 5 (conta de outra pessoa que nunca foi usuária de teste), entrou sem aviso? Mande a linha `GOOGLE_NATIVE` do logcat se abriu o navegador.

## 1. Preços e pesos das etapas 4a e 4b (APROVADOS pelo Marco em 2026-11-04: "aprovo tudo")

### 1a. Peças novas

Valores em yen (¥). "Etapa" é a etapa da revisão T-272 em que a peça foi criada.

| Nome (pt-BR) | id | Preço (¥) | Peso (kg) | Etapa | Pasta de capturas |
| --- | --- | --- | --- | --- | --- |
| Grade larga de lâminas cromadas | grille_panel_louver | 20.000 | 60 | 4a | docs/capturas_t272_e4a |
| Grade larga de colmeia e neon | grille_panel_neon | 22.000 | 60 | 4a | docs/capturas_t272_e4a |
| Radiador cromado com LED | grille_rad_chrome | 21.000 | 70 | 4a | docs/capturas_t272_e4a |
| Degrau de chapa xadrez (extensão do para-choque) | lip_checker_step | 24.000 | 120 | 4a | docs/capturas_t272_e4a |
| Barra dourada com âmbar (extensão do para-choque) | lip_gold_bar | 26.000 | 100 | 4a | docs/capturas_t272_e4a |
| Aba de LED (extensão do para-choque) | lip_led_wing | 21.000 | 85 | 4a | docs/capturas_t272_e4a |
| Defletor com neon (extensão do para-choque) | lip_neon_splitter | 19.000 | 80 | 4a | docs/capturas_t272_e4a |
| Canhões cromados (faróis auxiliares) | aux_cannon | 22.000 | 55 | 4a | docs/capturas_t272_e4a |
| Barras de LED (faróis auxiliares) | aux_led_bar | 18.000 | 40 | 4a | docs/capturas_t272_e4a |
| Faróis quadrados de neblina | aux_square_pair | 16.000 | 45 | 4a | docs/capturas_t272_e4a |
| Faróis duplos redondos | aux_twin_round | 19.000 | 60 | 4a | docs/capturas_t272_e4a |
| Frisos cromados triplos | trim_chrome_triple | 8.000 | 25 | 4a | docs/capturas_t272_e4a |
| Friso largo com LED | trim_led_band | 12.000 | 30 | 4a | docs/capturas_t272_e4a |
| LED do retrovisor (opção "Com LED" nas 6 hastes de retrovisor) | mirror_stay_l, mirror_stay_truss, mirror_stay_frame, mirror_stay_box, mirror_stay_chain, mirror_stay_grand (opção, não é peça nova) | 4.000 (pago uma vez) | não encontrado | 4a | docs/capturas_t272_e4a |
| Contorno de lâmpadas grandes – esquerda | boxlight_bulb_l | 9.000 | 14 | 4b | docs/capturas_t272_e4b |
| Contorno de lâmpadas grandes – direita | boxlight_bulb_r | 9.000 | 14 | 4b | docs/capturas_t272_e4b |
| Contorno de lâmpadas grandes – teto | boxlight_bulb_top | 9.000 | 14 | 4b | docs/capturas_t272_e4b |
| Contorno de blocos de LED – esquerda | boxlight_block_l | 10.000 | 15 | 4b | docs/capturas_t272_e4b |
| Contorno de blocos de LED – direita | boxlight_block_r | 10.000 | 15 | 4b | docs/capturas_t272_e4b |
| Contorno de blocos de LED – teto | boxlight_block_top | 10.000 | 15 | 4b | docs/capturas_t272_e4b |
| Contorno de neon contínuo – esquerda | boxlight_neon_l | 11.000 | 13 | 4b | docs/capturas_t272_e4b |
| Contorno de neon contínuo – direita | boxlight_neon_r | 11.000 | 13 | 4b | docs/capturas_t272_e4b |
| Contorno de neon contínuo – teto | boxlight_neon_top | 11.000 | 13 | 4b | docs/capturas_t272_e4b |
| Para-lama xadrez com LED | fender_checker_led | 26.000 | 120 | 4b | docs/capturas_t272_e4b |
| Para-lama cromado com nervuras | fender_chrome_ribs | 18.000 | 100 | 4b | docs/capturas_t272_e4b |
| Para-lama com pontos de LED | fender_led_dots | 22.000 | 105 | 4b | docs/capturas_t272_e4b |
| Para-lama com linha de neon | fender_neon_line | 21.000 | 100 | 4b | docs/capturas_t272_e4b |
| Degrau metálico com LED | step_metal_led | 7.000 | 38 | 4b | docs/capturas_t272_e4b |
| Degraus cromados com LED | kw_steps_led | 18.000 | 63 | 4b | docs/capturas_t272_e4b |

Observações:
- O "LED do retrovisor" não é peça nova: é uma opção paga uma vez nas 6 hastes que já existem. O peso dela não está
  registrado nos documentos, por isso "não encontrado".
- A etapa 5 (rodas) não criou peça com preço. A conferência dela é só visual (pasta `docs/capturas_t272_e5`).

### 1b. Peças refeitas (mesmo id, preço e peso de antes)

Estas peças mudaram de aparência ou de encaixe, mas o preço e o peso continuam os de antes. Confira só se a
aparência está boa.

| Nome (pt-BR) | id | Preço (¥) | Peso (kg) | Etapa | Pasta de capturas |
| --- | --- | --- | --- | --- | --- |
| Lábio do para-choque | bumper_extension_lip | 14.000 | 90 | 4a | docs/capturas_t272_e4a |
| Par de faróis auxiliares | aux_round_lamps_pair | 15.000 | 50 | 4a | docs/capturas_t272_e4a |
| Frisos frontais | front_trim_set | 6.000 | 25 | 4a | docs/capturas_t272_e4a |
| Contorno de luz – esquerda | boxlight_dash_l | 6.000 | 12 | 4b | docs/capturas_t272_e4b |
| Contorno de luz – direita | boxlight_dash_r | 6.000 | 12 | 4b | docs/capturas_t272_e4b |
| Contorno de luz – teto | boxlight_dash_top | 6.000 | 12 | 4b | docs/capturas_t272_e4b |
| Para-lama em arco com friso | fender_extension | 16.000 | 110 | 4b | docs/capturas_t272_e4b |

As 5 grades que já existiam (`grille_bars_led`, `grille_frame_chrome`, `grille_honey_sun`, `grille_slats_neon`,
`kw_grille`) ganharam regra de qual cabine elas servem. Preço e peso não mudaram.

### 1c. Fora desta lista de propósito

- Placas (T-279): já aprovadas pelo Marco.
- Baú e cilindro de teto, segunda parte do teto (T-282): já aprovados pelo Marco.
- Contorno de luz da porta de trás (`boxlight_dash_rear`): veio na etapa 6 (T-279), não nas etapas 4a e 4b.

---

## 2. Ouvir as vozes

> **Feito (T-293, 2026-11-04)**: você aprovou `reigi_f32` e `aniki_m40`; as duas agora têm as 24 falas completas
> (as 42 que faltavam foram geradas). Para ouvir tudo, use o mesmo passo a passo abaixo e clique em qualquer fala.
> A seção "Ouvir as 6 vozes novas (T-292)" no fim desta página é a conferência que está pendente.

Você vai ouvir 6 falas de 2 vozes: `reigi_f32` (feminina, educada) e `aniki_m40` (masculina, durona).

### Passo a passo (no PC, com o Godot)

1. Abra o Godot 4.7 e carregue a pasta `game` do projeto.
2. No painel **FileSystem** (lista de arquivos à esquerda), abra `res://scenes/tools/voice_test.tscn`.
   Pelo terminal também funciona: `godot --path game res://scenes/tools/voice_test.tscn`.
3. Aperte **F6** (executar a cena atual). Vai abrir uma tela com uma lista de vozes no alto.
4. Na lista de vozes, escolha **reigi_f32**. A lista de falas do lado esquerdo muda.
5. Clique nas falas **16**, **29** e **30**, uma de cada vez. Cada botão começa com o número da fala, depois o
   texto em japonês e a tradução em português. Ouça o áudio e leia a legenda.
6. Escolha **aniki_m40** na lista de vozes.
7. Clique nas falas **01**, **13** e **28**.

O que deve acontecer: ao clicar, a fala toca e a legenda aparece. Se o final do botão estiver escrito
"sem áudio", o arquivo daquela fala não existe e você ouve só o silêncio.

### As 3 respostas possíveis

Depois de ouvir, responda com uma destas opções:

1. **Aprovar**: a voz está boa. Ela segue para a geração das demais falas dela.
2. **Refazer com ajuste**: a voz não está boa, mas dá para melhorar. Diga o que mudar (por exemplo, mais grave,
   mais calma, mais rápida). A fala é gerada de novo com esse ajuste.
3. **Só uma**: aprova uma das duas vozes e a outra fica como está, sem gerar mais falas dela.

---

## 3. Pastas de capturas para olhar

Cada pasta tem folhas de imagem (`.png`) com antes e depois, dia e noite. Abra no explorador de arquivos.

| Pasta | O que olhar |
| --- | --- |
| docs/capturas_t272_e4a | Frente: grades por cabine, lábio e faróis auxiliares presos no para-choque instalado, frisos e LED do retrovisor. |
| docs/capturas_t272_e4b | Teto e laterais: deque esticado nas cabines planas, contorno de LED, escapamentos, escada, para-lamas e degraus com LED. |
| docs/capturas_t272_e5 | Rodas: a roda gira no lugar, sem sair de órbita e sem ficar oval. |
| docs/capturas_t272_e6 | Traseira: para-choque encostado na carga, placa e LED do contorno da porta de trás. |
| docs/capturas_t281 | Faróis auxiliares em qualquer para-choque da frente e placa do tanque na lateral. |
| docs/capturas_t282 | Segunda parte do teto: baú ou cilindro por cima ou por baixo do deque. |
| docs/capturas_t283 | Cargas abertas: caçamba tapada e aberta, pinturas e LED na caçamba, tampas da graneleira e da lona verde. |

## Medir o celular (T-289)
- Instale `builds/kaido-bakuso-debug.apk` (protocolo 29) e siga `docs/MEDICAO_CELULAR.md` (6 corridas com o "Medidor de desempenho (teste)" ligado em Opções > Avançado; cole o relatório na conversa).

## Neon de chão entre as rodas (T-291) — APROVADO em 2026-11-04

Os 4 modelos que você aprovou viraram peças NOVAS da loja (GARAGEM > LATERAL > Neon de chão). A peça de hoje
(`underglow_neon_dx`, 24.000 ¥, 18 kg) continua igual e à venda. Um neon de chão por vez (mesmo lugar).

| Nome (pt-BR) | id | Preço (¥) | Peso (kg) | Durab. | Destaque | Fama nec. | Cor de fábrica |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Neon de chão contínuo | underglow_tube | 22.000 | 16 | 25 | 18 | 20 | Cromo + ciano |
| Neon de chão tracejado | underglow_dash | 20.000 | 14 | 25 | 16 | 20 | Preto + rosa |
| Neon de chão de 2 linhas | underglow_twin | 26.000 | 20 | 25 | 22 | 20 | Preto + verde |
| Trilho de LED cromado | underglow_led | 28.000 | 24 | 35 | 22 | 20 | LED âmbar (trilho sempre cromado) |

Onde olhar: `docs/capturas_t291/` (`folha_modelos.png`: os 4 de noite/de perto/de dia; `folha_caminhoes_1.png` e
`folha_caminhoes_2.png`: 8 caminhões, lado direito, de perto, de dia e lado esquerdo; `folha_vizinhos_cor_dano.png`:
com saia, para-lama, degrau e escada, a peça de hoje, luz rosa e quebrado; `folha_garagem.png`: a garagem).
No Canter o lado esquerdo tem pouco neon (o tanque de combustível ocupa o lugar).

## Ouvir as 6 vozes novas de tom dramático (T-292)

São vozes ORIGINAIS (não imitam ninguém), todas em japonês, cada uma com o próprio jeito de falar. Por enquanto
só **3 falas de cada** existem; as outras mostram "(sem áudio)" (só legenda).

| Voz (id) | Nome na garagem | Tom pedido | Ouvir as falas |
| --- | --- | --- | --- |
| `boss_m50` | Sombrio, 50 anos | vilão grave, imponente, lento, arrogante | **01** (curta), **19** (longa), **16** (risada de desprezo) |
| `leader_m35` | Líder frio, 35 anos | calmo, frio, monótono, voz de líder | **02** (curta), **19** (longa), **30** (agradece) |
| `rookie_m18` | Novato teimoso, 18 anos | jovem, enérgico, gritado, teimoso | **01** (grito), **14** (longa), **30** (agradece) |
| `cool_f30` | Serena e fria, 30 anos | adulta calma, serena, fria, séria | **02** (curta), **19** (longa), **30** (agradece) |
| `fierce_f20` | Brava e decidida, 20 anos | jovem forte, expressiva, brava | **01** (grito), **26** (longa), **29** (provoca) |
| `gentle_f18` | Tímida e gentil, 18 anos | jovem suave, tímida, voz baixa | **10** (curta), **27** (longa), **30** (agradece) |

Passo a passo: igual à seção 2 (abra `res://scenes/tools/voice_test.tscn` e aperte **F6**; escolha a voz na lista
do alto, ela aparece como `boss_m50  (Sombrio, 50 anos, onda 3)`; clique nas falas da tabela). Também dá para
ouvir os arquivos direto no Windows: `game/assets/audio/voices/<voz>/<voz>_<fala>.ogg` (ex.:
`game/assets/audio/voices/boss_m50/boss_m50_19.ogg`). Na garagem (MECÂNICA > BUZINA > VOZ DO PILOTO) as 6 já
aparecem pelo nome; o toque curto toca a provocação padrão, que ainda não tem áudio em algumas (só a legenda).

Responda, para cada uma: **aprovar** (gerar as outras 21 falas dela), **ajustar** (diga o que mudar: mais grave, mais
lenta, menos infantil...; refazer a voz custa ~107 créditos) ou **descartar** (sai do jogo). Observação: o vilão e a
tímida falam devagar/hesitando, então algumas falas passam de 2,5 s (o jogo espera a fala acabar).

## Ouvir as vozes de OUTRA PESSOA para cada personagem (T-294) — APROVADAS e no jogo (T-295, ver o fim)

**O que você disse:** as masculinas pareciam a mesma pessoa, só mais animada ou mais brava.
**O que a medida mostrou:** você tinha razão. Medi o "timbre" (a cor da voz) de cada uma. Entre as 6 masculinas que
existem, os 15 pares ficaram abaixo do limite de pessoas diferentes; o líder e o novato deram 0,08, o mesmo número
que dá quando comparo uma pessoa com ela mesma. O Voice Design (as vozes inventadas por texto) sempre puxa para o
mesmo timbre. Entre as femininas, a durona (`anego_f30`), a educada (`reigi_f32`) e a serena (`cool_f30`) também
eram quase a mesma mulher.

**O que mudou:** cada personagem ganhou uma CANDIDATA, que é a voz de outra pessoa de verdade, japonesa, tirada da
biblioteca de vozes do ElevenLabs (o dono da voz autorizou o uso; não imita ninguém; licença em
`docs/AUDIO_FONTES.md`). Também mudei o JEITO DE FALAR de cada uma (gírias, sotaque, ritmo). Nada no jogo mudou:
a corrida e a garagem continuam com as vozes de hoje até você aprovar.

### Como ouvir antiga × nova lado a lado

1. Abra o Godot, no painel **FileSystem** abra `res://scenes/tools/voice_test.tscn` e aperte **F6**.
2. No alto, escolha a voz na lista (ex.: `oyaji_m60`). Aparece em rosa "Candidata T-294 (outra pessoa): ...".
3. Nas falas **01**, **17** e **30** há um botão **NOVA** à esquerda. **NOVA** = a pessoa nova. O botão comprido da
   fala = a voz de hoje (quando ela existe). As três falas são as mesmas em todos os personagens: "sai da frente",
   "vou na frente" e "valeu", então dá para comparar uma pessoa com a outra dizendo a mesma coisa.
4. Sem o Godot: os arquivos estão em `game/assets/audio/voices_v2/<voz>/<voz>_01.ogg` (e `_17`, `_30`); dá dois
   cliques no Windows.

| Personagem | Pessoa nova (jeito de falar) | O que ela diz nas 3 falas | Voz de hoje para comparar |
| --- | --- | --- | --- |
| `yankii_m35` | grave e rouco, uns 30 anos; yankii de Kanto que arrasta as vogais | どけっつってんだろ、ゴラァ！ · わりぃなぁ、お先ぃ！ · へっ、ありがとよぉ。助かったぜ。 | 01, 17, 30 |
| `oyaji_m60` | homem de verdade com uns 60 anos, calmo e firme; fala de velho ("washi", "-wai") | どかんか、若造！ · すまんのう、先に行かせてもらうぞ。 · ありがとよ。助かったわい。 | 01, 17, 30 |
| `reigi_m30` | voz limpa e bem articulada, de locutor; keigo frio | 退いていただけますか。 · 失礼、お先に。 · ありがとうございます、助かりました。 | não tinha voz (rival Lua Cromada) |
| `aniki_m40` | caminhoneiro de Osaka de uns 40 anos, fala kansai de verdade, voz grossa | どかんかい、ボケェ！ · すまんな、先行かしてもらうで。 · おおきに。ほんま助かったわ。 | 01, 17, 30 |
| `boss_m50` | vilão: voz forte e pesada, lento e arrogante | どけ、雑魚が。 · ふっ…先に行かせてもらう。 · 礼を言う。助かった。 | 01 |
| `leader_m35` | voz grave e calma, sem emoção, frases curtas | どけ。 · 先に行く。 · 感謝する。 | 30 |
| `rookie_m18` | rapaz de 20 e poucos anos, voz clara e jovem; fala de calouro ("-ssu", "senpai") | どけどけーっ！ · すんません先輩、お先っす！ · あざっす！マジ助かったっす！ | 01, 30 |
| `anego_f30` | atriz versátil, voz mais aberta e expressiva; irmã mais velha que manda | どきなっ！ · 悪いねぇ、お先に失礼するよ。 · ありがとね、助かったよ。 | 01, 17, 30 |
| `cool_f30` | voz baixa, séria e contida | どいて。 · 先に行くわ。 · ありがとう。助かったわ。 | 30 |
| `gentle_f18` | voz suave e natural (não infantil), fala com hesitação | あの…どいてください… · す、すみません、お先に…！ · あ、ありがとうございます…！助かりました。 | 30 |

`reigi_f32` (aprovada na T-293) e `fierce_f20` (brava) ficam como estão: medidas contra as novas, já são outras
mulheres. Para o yankii testei também outra pessoa (mais nova e agitada); ficou parecida com o novato e o aniki nas
falas gritadas, então deixei a grave e rouca. Se quiser ouvir: `audio_src/voices/_t294_alt/yankii_m35_j1cK/ogg/`.

Algumas amostras passam de 2,5 s (o jeito novo de falar é mais arrastado: yankii 30, aniki 17 e 30, oyaji 17,
anego 17 e 30, tímida 17 e 30). O jogo espera a fala acabar; se ficar longo demais, dá para pedir mais rápido.

**O que você decide, para cada personagem:**

1. **Trocar**: a pessoa nova fica. Depois eu escrevo as outras 21 falas no jeito novo e gero (cerca de 1.000 a 1.150
   créditos por personagem com 2 tomadas; os 10 juntos dão uns 10.000 a 11.500 créditos, de ~59.700 livres).
2. **Manter a de hoje**: a candidata sai, nada muda.
3. **Outra pessoa**: diga o que mudar (mais velho, mais grave, mais rouco...). Ouvir outra candidata custa ~60
   créditos (3 amostras, 2 tomadas).

Também diga se gosta dos sotaques (o aniki e o veterano têm voz do Kansai; o aniki fala kansai-ben) e das gírias novas.

## Vozes novas NO JOGO (T-295) — o que conferir

As 10 pessoas que você aprovou agora são as vozes do jogo, com as **24 falas** de cada uma, no jeito novo de falar
(yankii rouco de Kanto, veterano com fala de velho, educado em keigo, aniki em kansai-ben, vilão, líder seco,
novato "-ssu", durona, serena e tímida). `reigi_f32` e `fierce_f20` continuam como estavam (a brava ainda tem só
as 3 amostras dela). As vozes antigas saíram do jogo; os arquivos estão guardados em `audio_src/voices/_antigas_t295/`.

Como ouvir: abra `res://scenes/tools/voice_test.tscn`, aperte **F6**, escolha a voz no alto e clique nas falas (todas
têm som agora). Na corrida, os rivais e os bots já falam com as vozes novas; na garagem (MECÂNICA > BUZINA > VOZ DO
PILOTO) a voz escolhida também. O rival Lua Cromada (`reigi_m30`) passou a ter voz.

Vale ouvir principalmente:
- As falas que ficaram **mais longas que 2,5 s** (o jogo espera a fala acabar): a maior agora tem 3,6 s. As que
  passavam de 3,6 s foram refeitas mais rápidas.
- `yankii_m35_28` e `aniki_m40_28` ("abre caminho..."): o leitor dizia "doa/mitsu" no lugar de 道 (michi); foram
  refeitas com みち em hiragana e agora dizem "michi".
- `oyaji_m60_12` (遅いのう): ficou a tomada que diz "nō" (a outra dizia "naa").

Se alguma fala soar errada, diga o arquivo (ex.: `aniki_m40_09`): refazer uma fala custa ~15 créditos.

## Som do motor pelos seus favoritos (T-298) — ouvir e decidir

Você escolheu 8 sons (3 do ElevenLabs e 5 dos loops sintetizados; nenhuma gravação real nem o sintetizador novo).
**(Superado pela T-418: o padrão agora é o som novo "el"; os loops sintetizados são a opção "antigo".)** O jogo usava **os loops sintetizados** como padrão, com o 6 cil. refeito para soar como os seus favoritos.

Como ouvir antes × depois (sem abrir o jogo): abra a pasta `docs/audio_t298/` e leia o `README.md`. O primeiro trio é
`antes_6cil_padrao.wav` (o que tocava até hoje), `depois_6cil_padrao.wav` (o novo padrão) e
`eleven_6cil_padrao.wav` (ElevenLabs). Cada arquivo tem 26 s: lenta, aceleração trocando marchas, freio-motor, freada.

No jogo: Opções > Áudio > **Som do motor** tem Padrão (= loops), Loops sintetizados, Gravação real, Sintetizador novo,
Mistura e, novo, **Antigo (ElevenLabs)**. Vale na próxima corrida e na prévia da garagem. Na cena de teste
(`res://scenes/tools/engine_audio_test.tscn`, F6), a linha "Som" troca entre os mesmos modos; aperte DIRIGIR.

**Decisão que falta**: para o 6 cil. (padrão e preparado), ficar com os **loops ajustados** (padrão de hoje) ou voltar ao
**ElevenLabs** como padrão (o V8 e o Canter ficam nos loops, porque o V8 do ElevenLabs você não escolheu e o Canter
não tem som do ElevenLabs).

## Imagens novas nos caminhões (T-299) — APROVADO em 2026-11-05 (preços); decisões que faltam abaixo

As 17 imagens de `docs/Murais/Pinturas` estão no jogo (grupo **Pinturas** da garagem). A mesma imagem pode ir na
lateral E na traseira (peças separadas; teto nos 2 dragões). Funciona nos baús, na caçamba e nas tampas da graneleira
e da Lona verde (escolha a imagem na ficha da tampa).

**Como ver no PC**: abra o jogo > Garagem > DECORAÇÃO > Lateral (Mural) / Traseira (Pintura da traseira) / Teto, botão
**Pinturas**, clique numa peça: o caminhão mostra a prévia antes de comprar. Prints prontos em `docs/capturas_t299/`:
`animal_laterais.png`, `animal_traseiras.png` (e o mesmo para `demon`, `dragon`, `mascara`), `cargas_abertas.png`,
`teto.png`, `garagem.png`; os recortes de cada imagem em `recortes_<grupo>.jpg` (ciano = mural, rosa = traseira, amarelo = teto).

| Tipo | Quantas | Preço (¥) | Destaque | Peças |
| --- | --- | --- | --- | --- |
| Mural (os 2 lados) | 9 | 30.000 | +22 | Panteras negras sob a lua; Tigre branco sob a lua mística; Oni sob a lua (cheia e vermelha); Oni do templo e da sakura; Dragão da lua dourada e do sol vermelho; Dragões celestiais (verde e vermelho); Máscaras oni de sakura; Máscaras oni: ondas e neon; Hannya sob o sol vermelho |
| Pintura da traseira | 20 | 14.000 | +12 | uma por imagem (17) + galeria de máscaras (as 6) + máscara oni vermelha e dourada, oni negra e dourada e kitsune (só existem na galeria) |
| Pintura do teto | 2 | 12.000 | +10 | Dragão da lua dourada; Dragão verde das montanhas |

**Decisões que faltam**:
1. **Galeria de máscaras**: hoje = 1 traseira com as 6 máscaras (rearrumadas em 2 colunas x 3 linhas) + 3 traseiras
   dos painéis que só existem nela. Opções: (a) ★ deixar assim; (b) também um mural com a galeria; (c) os 6 painéis como 6
   traseiras (3 repetem imagens que já existem sozinhas, com menos nitidez).
2. **Grupo**: ficaram em **Pinturas** (o nome da sua pasta). Se preferir em **Wallpapers** (onde está a Praia), é só dizer.
3. Os murais anime soltos em `docs/Murais` (`laterado D.jpeg`, `lateral*.png/jpeg`, T-242) **continuam fora do jogo**:
   estão esperando você aprovar `docs/capturas_t242/anime_proposta.png`. Quer que eu coloque (grupo Wallpapers, ~+4 MB)?

Peso no APK: +14,0 MB (as 31 peças; repetir a imagem na traseira/teto não pesa nada a mais). Para ver no celular é
preciso um APK novo (só quando você pedir).

## T-300 — nome novo e menu principal (2026-11-05) — A CONFERIR

**Como ver no PC**: abra o jogo normalmente. A tela inicial já é a nova.
- Passe o mouse (ou use as setas / o controle) pelas faixas: cada uma acende, dá um pulinho, faz "tac" e a câmera vai
  ao lugar dela (mapa na mesa, balcão de fretes, oficina com a porta abrindo, pátio com os rivais...). Enter/clique
  confirma (taiko e 0,3 s) e abre a tela.
- Clique no caminhão (ou aperte **H**) para buzinar: os faróis acendem.
- O dinheiro, a fama e o código ficam nas placas do canto; o rádio embaixo à direita mostra o progresso.
- DIÁRIO (faixa pequena, embaixo) = recordes por trecho e o botão NOVA CARREIRA (saiu da lista principal).
- Prints: `docs/capturas_t300/folha_pc_1920x1080.png`, `folha_pc_1600x900.png`, `folha_pc_1366x768.png`,
  `folha_celular_2400x1080_media.png`, `sequencia_camera_1920x1080.png` (6 quadros de cada movimento) e as telas
  `tela_*.png`. Vídeo: `builds/t300_menu_camera.avi`.

**Decisões que faltam**:
1. **Personagem Rival1** (`docs/Referencias/chefe_01/Rival1`, Meshy + Mixamo): ★ (a) não usar no menu agora (a cena já
   está cheia e o celular agradece); (b) motorista encostado no caminhão no menu (animação parada em loop; +1 modelo com
   esqueleto, custo a medir no celular); (c) só na abertura do duelo do chefe. A licença do modelo Meshy precisa ser
   conferida antes de qualquer uso.
2. **Toque no celular**: hoje 1 toque já confirma (a câmera começa a ir e a tela abre em 0,3 s). Se preferir
   "1º toque mostra o lugar, 2º toque entra", é só dizer.
3. Rótulo embaixo do ícone no Android: **Chrome Dynasty** (o nome inteiro não cabe). O título da janela no PC e o .exe
   usam o nome inteiro.

## T-301 — Rival1 nas telas e na apresentação (2026-11-05) — A CONFERIR

Licença do modelo (Meshy + Mixamo): conferida por você, pode usar (registrado em `game/assets/LICENCAS.md`).

**Como ver no PC**:
- Menu > **CAMPANHA**: agora abre uma tela antes da corrida, com o próximo trecho e a "foto" do rival numa placa dourada.
  O Rival1 é o **chefe** (Imperador da Estrada): aparece quando o próximo trecho é o da Montanha ou quando tudo já foi
  vencido. Os outros rivais mostram o piloto desenhado de antes. CORRER começa a corrida.
- Menu > **FRETES**: no rodapé, a plaquinha com o rosto do chefe e "aceita o desafio" / "ainda recusa".
- **Apresentação**: corra o Trecho 3 (Montanha, o do chefe) — na abertura do duelo ele fica em pé, de braços cruzados,
  ao lado do caminhão dourado, e a foto dele aparece na faixa do piloto.
- Prints: `docs/capturas_t301/` (`pc_campanha*.png`, `pc_fretes.png`, `cel_*.png`, `apresentacao_pc*.png`,
  `apresentacao_cel.png`) e custo em `docs/capturas_t301/medidas.txt`.

**Decisões que faltam**:
1. **Quem usa o modelo**: ★ só o chefe (hoje) / todos os rivais com o mesmo Rival1 (o mesmo rosto para 4 pessoas,
   incluindo a Trovão Rosa) / esperar modelos novos para os outros.
2. **Tela de Campanha** antes da corrida (1 toque a mais): ★ manter / voltar a ir direto para a corrida e mostrar a foto
   só nos Fretes.
3. Qualidade Baixa fica sem o 3D (só a foto). Na Média (celular) o 3D aparece; o custo medido no PC foi ~3% de FPS.

## Murais anime no jogo (T-303) — APROVADO em 2026-11-05

Os 5 murais anime que você aprovou estão na garagem, botão **Wallpapers** (junto com a Praia): DECORAÇÃO > Lateral
(Mural), Traseira e Teto. Prints em `docs/capturas_t303/`: `laterais.png` (direita e esquerda, dia e noite, 4 caminhões),
`traseiras.png`, `cargas_abertas.png` (caçamba, graneleira, Lona verde), `teto.png`, `garagem.png` e `recortes_anime.jpg`.

| Tipo | Quantas | Preço (¥) | Destaque | Peças |
| --- | --- | --- | --- | --- |
| Mural (os 2 lados) | 5 | 30.000 | +22 | Dama do quimono na cidade neon; Dama do quimono vermelho e ondas; Damas da lua; Dama cyber e glicínias; Dama da raposa e borboleta azul |
| Pintura da traseira | 6 | 14.000 | +12 | cidade neon (1) e (2), quimono vermelho (1) e (2), dama da lua e do torii, dama cyber e o dekotora |
| Pintura do teto | 1 | 12.000 | +10 | Cidade neon e a dama do quimono |

O que mudou da proposta: o rosto agora olha sempre para a frente do caminhão (algumas imagens foram espelhadas; nenhuma
tem texto) e no "cyber" a imagem com o carro (tem placa) foi para o lado esquerdo. As 4 faixas da `lateral 3.png` são
baixas demais para a porta de trás, então só viraram murais. Peso no APK: +4,3 MB.

## T-304 — mapa da estrada na tela de Campanha (2026-11-05) — A CONFERIR

**Como ver**: menu > CAMPANHA. À esquerda a carinha do chefe; no meio o mapa de Kanto com os 3 trechos (dourado = vencido,
rosa = o próximo, cinza com cadeado = ainda precisa de Fama), VOCÊ no início do próximo trecho e o chefe no fim da estrada
da Montanha; à direita o próximo trecho, o recorde e CORRER.
Prints dos 6 casos (perfil novo, meio, trecho do chefe, rival que recusa, trecho fechado por Fama, tudo vencido):
`docs/capturas_t304/folha_pc.png` e `folha_celular.png` (e cada um em `pc_*.png` / `cel_*.png`).

**Mudou uma regra**: se o próximo trecho ainda precisa de Fama, a tela agora mostra esse trecho e quanto falta (antes dizia
"todos concluídos" por engano). Nada mais a decidir.

## T-308 etapa 1 — cerimônia do fim da corrida (2026-11-05) — A CONFERIR

**Como ver**: termine qualquer corrida (Campanha ou Fretes). Na tela de resultado o PAGAMENTO e a Fama sobem contando com
moedas; depois a placa da NOTA cai com o taiko (letra S, A, B ou C) no canto direito; se você bateu o recorde
do trecho, ganhou o trecho pela primeira vez, melhorou a nota ou terminou com o maior Destaque de sempre, a faixa rosa
NOVO RECORDE aparece à esquerda do título com brilho. Toque na tela (ou qualquer tecla/botão) para pular; toque de novo
em CONTINUAR. Sem corrida: `godot --path game res://scenes/race/race3d.tscn -- --demo=result` (também `result_first`,
`result_lose`, `result_timeout`).
Prints (PC 1920x1080 e celular 2400x1080): `docs/capturas_t308_e1/` (contando, placa caindo, final, primeira vitória
com S, derrota, tempo esgotado).

**Para aprovar**: a regra da nota (tabela em `docs/BALANCEAMENTO.md`, "Nota da corrida"). A nota não muda dinheiro.

## T-351 — mãos do motorista e aro do volante refeitos (2026-11-11) — A CONFERIR

**Como ver**: corrida com qualquer cabine, tecla F (câmera de dentro). Luvas brancas em 10 e 2 horas, dedos por cima
do aro, polegares ao longo, mãos acompanham o volante.

**Prints**: `docs/capturas_t351/folha_antes_depois_7_cabines.jpg` (as 7 cabines, antes × depois) e
`docs/capturas_t351/folha_antes_depois_olhar_normal_noite_celular.jpg` (olhar normal, noite, celular).

**Decidir**: o aro ficou redondo e mais fino (4,2 cm) no lugar da faixa larga: aprova?

## T-352 — deques do 2º nível como cartões normais na garagem (2026-11-09) — A CONFERIR

**Como ver** (no celular ou no PC, pela garagem):
1. Menu → **GARAGEM** → **DECORAÇÃO** → **TETO**.
2. Em "Deque frontal", instale um deque de canhões ou de caixa.
3. Vá para **"Segunda parte do teto"** e role: depois dos baús/cilindros aparecem os deques como cartões comuns
   (sem título "2º NÍVEL", sem botões próprios).
4. Toque num deque: o caminhão mostra ele em cima do deque da frente. Use **COMPRAR E INSTALAR**: o cartão passa a
   dizer **INSTALADA** e um baú que estivesse ali sai, mas continua comprado.
5. **REMOVER** tira o deque de cima e ele continua comprado.

Prints (1600x900) em `docs/capturas_t352/`: `1600x900_sem_deque.png` (sem deque, com a dica),
`1600x900_deque_em_cima.png` (deque em cima, INSTALADA e REMOVER), `1600x900_deque_em_cima_fim_da_lista.png` (o
deque no fim da lista) e `1600x900_bau_instalado_opcoes.png` (baú de teto instalado, com as opções).

**Decidir**: nada. Se quiser misturar os deques com os baús por preço, é uma linha de mudança; avise.

## T-348 — interior detalhado das cabines (2026-11-08) — A CONFERIR

**Como ver**: dentro da cabine (tecla F na corrida), nas 7 cabines; prints e folhas em `docs/capturas_t348/`
(`folha_pc_dia.png`, `folha_pc_noite.png`, `folha_pc_pecas_e_olhar.png`, `folha_celular.png`).

**Decidir**:
- (a) em qual plano do Tripo você gerou o volante? Plano gratuito costuma exigir crédito CC BY; plano pago dá uso
  comercial. Se não quiser depender disso, apague `game/assets/vehicles/dekotora/interior/wheel_t348.glb` e o volante
  por código volta sozinho.
- (b) olhar da câmera de dentro: −7° (mais painel, volante e mãos) ou voltar a −4° da T-325 (mais estrada; trocar
  `PITCH_DEG` em `game/scripts/road3d/cockpit/cockpit_layout.gd`).

---

## T-347 — som próprio de cada escapamento e motor mais real (2026-11-08) — A CONFERIR

**Como ouvir**: `docs/audio_t347/README.md` (antes × depois de cada escapamento, com fone).

**Decidir**:
- (a) escapamento alto soma ao escape (atual) ou substitui;
- (b) manter o "pssh" da turbina nas trocas;
- (c) se quer ir além com gravações reais CC0 de escapes.

---

## T-340 — modo das luzes por peça e neon de chão com cor e modo (2026-11-08) — A CONFERIR

**Como ver**: menu → Garagem → DECORAÇÃO → escolha uma peça com luz → na **ficha** da peça aparece **Modo das luzes**
(Fixas, Sequencial, Alternado, Respirando). A seção LUZES da DECORAÇÃO saiu. O **neon de chão original** agora troca de
cor (grade de 11 cores) e tem o mesmo modo na ficha.

**O que conferir**:
- A ficha de peça com luz mostra o Modo das luzes (Fixas, Sequencial, Alternado, Respirando).
- A DECORAÇÃO não tem mais a seção LUZES.
- O neon de chão original troca de cor.
- O sequencial corre no chão (a onda passa pelo neon).

**Prints** em `docs/capturas_t340/`:
- `folha_neon_cores_modos.png`: cores e modos do neon de chão.
- `1600x900_neon_original_ciano_sequencial_1.png`, `1600x900_neon_tubo_rosa_sequencial_1.png`: sequencial correndo.
- `1600x900_ficha_neon_chao_original.png`, `1600x900_decoracao_sem_luzes.png`: ficha e decoração sem LUZES.

---

## T-339 — placas do teto da carga e caminhão de fábrica limpo (2026-11-08) — A CONFERIR

**Como ver**: menu → Garagem → DECORAÇÃO → **TETO** → **Placas do teto da carga**. As 5 placas ficam no início e no
fim do baú fechado (não cabem na caçamba, graneleira nem Lona verde). Na ficha, escolha **FRENTE**, **TRÁS** ou
**AS DUAS**. O caminhão de fábrica também ficou limpo nas miniaturas.

**As 5 placas** (nomes pt-BR do jogo; preços e peso = PROPOSTA, em `docs/BALANCEAMENTO.md`):
- Andon clássico: 16.000 ¥
- Placa neon: 22.000 ¥
- Letreiro de lâmpadas: 28.000 ¥
- Placa tripla com artes: 34.000 ¥
- Andon em arco: 38.000 ¥

**Prints** em `docs/capturas_t339/` (em 1600x900 e 1200x540):
- `placas_bau_medio_classico`, `placas_bau_leve_neon`, `placas_aluminio_tripla`, `placas_bau_medio_lado`,
  `placas_canter_arco`, `placas_longo_lampadas`: placas nas cargas.
- `corrida_placa_de_tras.png`: câmera de trás da corrida.
- `previa_so_frente.png`: prévia antes de comprar.
- `graneleira_nao_cabe.png`: graneleira com aviso de que não cabe.
- `padrao_limpo_bau_medio`, `padrao_limpo_canter`, `padrao_limpo_graneleira`: caminhão de fábrica limpo.

**Para o Marco decidir**:
1. Gueixa do baú rosa: manter (recomendado, decisão T-272 P5) ou vender o baú limpo com a gueixa grátis na loja?
2. Placas iguais na frente e atrás (como está) ou dois lugares com placas diferentes?
3. Aprovar os preços PROPOSTA de 16.000 a 38.000 ¥ (peso 55–80 kg, tabela em `docs/BALANCEAMENTO.md`)?

---

## T-337 — pinturas exclusivas do Chefe 1 (Ryū): mural, traseira e teto (2026-11-08) — A CONFERIR

**Como ver**: menu → Garagem → DECORAÇÃO → LATERAL → **Mural**; depois **TRASEIRA** e **TETO**. Antes de vencer o
chefe, cada peça aparece num cartão com cadeado e o texto "Vença Ryū". Para destravar: vença o chefe Ryū na Campanha
ou use Opções > Avançado > Modo de teste.

**As 3 peças** (nomes pt-BR do jogo; valores propostos por mim, para você aceitar ou mudar):
- **Mural: Dragão Ryū e Determinação (exclusivo)**: 60.000 ¥, Fama +46.
- **Traseira: Olho do Dragão Ryū (exclusiva)**: 30.000 ¥, Fama +26.
- **Teto: Dragão Ryū e a Força (exclusivo)**: 24.000 ¥, Fama +20.
- Estas peças só contam para revenda a 50%.

**O que mudou**:
- Laterais: o mural agora é composto para os dois lados. Esquerda: faixa de cima espelhada com o kanji 龍 sem
  espelho. Direita: faixa do kanji 決意 alargada.
- Traseira e teto: pinturas novas do Ryū, com texturas de dia e de noite.

**Prints** em `docs/capturas_t337/`:
- `laterais.png`: as duas laterais do mural.
- `traseira_teto.png`: traseira e teto.
- `garagem_travada.png`, `garagem_travada_mural.png`: cartões com cadeado.
- `garagem_destravada.png`, `garagem_destravada_mural.png`, `garagem_destravada_teto.png`: depois de destravar.
- `texturas_dia_noite.jpg`: texturas de dia e de noite.

**Para o Marco decidir**:
1. Aprova o visual das laterais compostas (esquerda: faixa de cima espelhada com o kanji 龍 sem espelho; direita:
   faixa do kanji 決意 alargada) e os 3 valores (Mural 60.000 ¥ / +46, Traseira 30.000 ¥ / +26, Teto 24.000 ¥ / +20)?
2. O caminhão do chefe deve passar a usar as pinturas novas nos níveis 1 a 3, no lugar do Dragão de Naniwa?

---

## T-354 — A DECIDIR/CONFERIR (2026-11-11)

Etapas 1 e 2 prontas: 3 pistas com 4 climas (noite, noite com chuva, dia, entardecer), durações novas e Corrida rápida com escolha de trecho e clima.

1. **Conferir no celular:** a montagem da corrida passou de ~3-4 s para ~4-5,5 s e ganhou +110 a +179 MB de memória. A Cidade com túnel é a mais pesada.
2. **APK antigo não entra em sala nova** (protocolo 33): quem tiver APK antigo precisa atualizar para entrar em sala nova.
3. **Pedaço novo das pistas** é cenário gerado, sem atrações únicas.

Respostas do Marco (2026-11-11), já aplicadas:
- (1) Corrida rápida com escolha de trecho e clima (sem recorde, sem encontro, sem prazo).
- (2) Esconder recordes antigos dos trechos curtos (nada apagado; o antigo vai para `old_best`).
- (3) +50% de frete e prêmio de etapa; Fama igual.

Passo a passo (celular ou PC):
1. Menu → CORRIDA RÁPIDA abre a tela de escolha (captura: `docs/capturas_t354/quick_picker.png`).
2. Escolher Litoral e "Noite com chuva" e apertar CORRER: deve ter chuva, 4 caminhões e sem prazo.
3. Ao terminar, o Diário não muda.
4. No Diário, os tempos antigos dos trechos aparecem como "sem recorde". Ao vencer uma etapa ou um frete, o tempo novo aparece.
5. Conferir os valores novos de frete e prêmio no Mercado e na Campanha.
6. Outras capturas em `docs/capturas_t354/`: `kanto_1_coast_day_4100.png`, `kanto_2_viaduct_night_rain_4300.png`, `kanto_3_mountain_dusk_3600.png`, `kanto_3_mountain_night_1000.png`.

---

## T-336 — OPÇÕES refeitas com o kit (T-328 fase 2, tela 4 de 4, a última) (2026-11-07) — A CONFERIR

**Como ver**: menu → CONFIGURAÇÕES (ou, na corrida, pausa → CONFIGURAÇÕES). Sem mexer no seu perfil:
`godot --path game res://scenes/menu/main_menu.tscn -- --screen=options --demo-body=base --options-tab=graphics`
(abas `controls`, `graphics`, `audio`, `account`, `advanced`; `--options-scroll=end` = rolado até o fim; `--lang=en`;
`--reduce-ui-fx`). As opções mostradas são as do seu PC; só abrir não grava nada. Prints em `docs/capturas_t336/antes/`
e `docs/capturas_t336/depois/` (`pc_1920x1080_*`, `pc_1366x768_*`, `celular_2400x1080_*`; `pausa` = dentro da corrida).

**O que mudou (só o visual; as opções, os valores padrão e o que cada uma faz são os mesmos)**:
- Topo: marca "CD" e a faixa laqueada **OPÇÕES** em ouro com o brasão da engrenagem.
- Esquerda: placa de aço com as 5 abas em **teclas** (a escolhida afundada, letras douradas, lâmpada verde).
- Direita: placa de aço com o nome da aba gravado e as opções em **grupos** (plaquinha de latão gravada + vidro escuro):
  Controles = Geral / Toque e vibração / Teclado e controle; Gráficos = Tela / Efeitos da corrida / Conforto / Câmera /
  Cabine; Áudio = Volume / Motor / Vozes dos rivais; Conta = Código do jogador / Perfil; Avançado = Testes / Explorador /
  Modo Criador (só na versão de teste).
- Liga/desliga = **interruptor de metal** (alavanca + LED verde; tocar no texto também vira). Volumes e tamanho dos botões
  = **barra de LED** que se arrasta, com teclas **-** e **+** (um passo de 5%) e o número no painel. Qualidade gráfica e
  dificuldade dos chefes = **blocos de LED** acesos até o nível escolhido (dificuldade em verde/âmbar/vermelho). As outras
  escolhas (idioma, fundo do menu, câmera, retrovisor, balanço, som do motor, legenda) = **teclas** lado a lado (a
  escolhida afundada com a lâmpada); antes eram listas que abriam.
- APAGAR PERFIL = a tecla vermelha com **tampa** do Diário: o 1º toque levanta a tampa e pede confirmação, o 2º apaga
  (os mesmos 2 toques de antes).
- Na pausa da corrida a pista fica escurecida atrás das placas (antes os botões da pausa apareciam por trás).
- "Reduzir efeitos da interface" está em Gráficos > Conforto e vale aqui também (as placas só aparecem; alavanca sem animação).

**Para o Marco decidir**:
1. Aprovar as Opções novas (prints `depois/` lado a lado com os `antes/`). Dá para ler e tocar no celular?
2. As **abas usam ícones de linha** (controle, monitor, alto-falante, pessoa, chave), porque a folha de brasões não tem
   brasão de controle, tela ou som. Quer brasões próprios para as 5 abas (desenhos novos no estilo da folha)?
3. Os nomes dos grupos (Geral, Conforto, Efeitos da corrida...) são novos. Algum nome trocar?

### Fase 2 inteira (T-333 a T-336): as 4 telas refeitas com o kit
- **Garagem** (T-333), **Mercado de fretes** (T-334), **Diário** (T-335) e **Opções** (T-336) agora falam a mesma língua da
  Vitória/Derrota: placas de aço rebitadas, faixa laqueada com o título em ouro, placas de madeira com dinheiro/Fama,
  vidro escuro, papel com carimbo, teclas com lâmpada, LED e no máximo um neon por tela; sem japonês na interface.
- Nada de regra, preço, save ou opção mudou nas 4. O que mudou no jeito de usar: aceitar frete em 2 toques no celular
  (T-334) e as listas que abriam nas Opções viraram teclas (T-336).
- Perguntas ainda abertas das 4 telas: brasões das subcategorias da garagem (T-333), 1 ou 2 toques para aceitar frete e
  brasões de cidade/montanha (T-334), tampa da NOVA CARREIRA com 1 ou 2 apertos e pautas vazias (T-335), brasões das
  abas e nomes dos grupos (T-336).

---

## T-335 — DIÁRIO DE DIREÇÃO refeito com o kit (T-328 fase 2, tela 3 de 4) (2026-11-07) — A CONFERIR

**Como ver**: menu → DIÁRIO. Sem mexer no seu perfil:
`godot --path game res://scenes/menu/main_menu.tscn -- --screen=diary --campaign-demo=recusa --diary-demo=records`
(perfil de demonstração com o trecho 1 vencido e o trecho 2 perdido; também `--campaign-demo=novo` = perfil novo,
`--demo-body=base --diary-demo=all` = tudo vencido, `--diary-demo=career` = a confirmação de NOVA CARREIRA aberta,
`--lang=en`, `--reduce-ui-fx`). Prints em `docs/capturas_t335/antes/` e `docs/capturas_t335/depois/`
(`pc_1920x1080_*`, `pc_1366x768_*`, `celular_2400x1080_*`).

**O que mudou (só o visual; recordes, tempos, posições e o save são os mesmos)**:
- Topo: marca "CD" e a faixa laqueada **DIÁRIO DE DIREÇÃO** em ouro com o brasão do livro; placas de madeira com
  TRECHOS VENCIDOS (1/3), DINHEIRO e FAMA.
- Meio: placa de aço **REGISTRO DE TRECHOS** com a **página de um caderno de bordo** (papel pautado, margem vermelha,
  lombada de laca com pesponto dourado). Cada trecho é uma entrada: brasão do cenário na margem, nome e uma linha
  pequena (cenário · km · rival), melhor tempo (m:ss,cc) e melhor posição em número de painel e a situação como
  **carimbo**: VENCIDO (vermelho) ou ABERTO (tinta escura); o bloqueado mostra o cadeado e a Fama que pede.
- Barra de baixo: VOLTAR (tecla) e **NOVA CARREIRA** como tecla vermelha com **tampa de segurança**: ao apertar, a
  tampa levanta e a confirmação aparece (a confirmação também ficou com a cara nova; CANCELAR começa com o foco).
- Entrada: as entradas aparecem uma a uma e o carimbo VENCIDO bate na página (o primeiro toque pula a animação).

**Para o Marco decidir**:
1. Aprovar o Diário novo (prints `depois/` lado a lado com os `antes/`). Dá para ler no celular?
2. A tampa da NOVA CARREIRA: hoje um aperto já levanta a tampa e abre a confirmação (como antes: 2 toques no total).
   Prefere que o 1º toque só levante a tampa e o 2º peça a confirmação (3 toques, mais difícil de apertar sem querer)?
3. A página com 3 trechos fica com muitas pautas vazias embaixo (o caderno "ainda sendo preenchido"). Está bom, ou
   prefere a placa mais baixa e o caminhão do menu aparecendo embaixo?

Depois: Opções (a última tela da fase 2) → FEITA na T-336 (acima).

---

## T-334 — MERCADO DE FRETES refeito com o kit (T-328 fase 2, tela 2 de 4) (2026-11-07) — A CONFERIR

**Como ver**: menu → FRETES (a casinha) → o mercado abre. Sem mexer no seu perfil:
`godot --path game res://scenes/menu/main_menu.tscn -- --screen=market --demo-body=base` (perfil de demonstração;
também `--campaign-demo=novo` = perfil novo com trechos de cadeado, `--campaign-demo=recusa` = o rival recusa,
`--demo-body=graneleira`, `--market-demo=done` = com um frete entregue no rodapé, `--lang=en`, `--reduce-ui-fx`).
Prints em `docs/capturas_t334/antes/` e `docs/capturas_t334/depois/` (`pc_1920x1080_*`, `pc_1366x768_*`,
`celular_2400x1080_*`).

**O que mudou (só o visual; contratos, sorteio, carga, peso, capacidade e regras são os mesmos)**:
- Topo: marca "CD" e a faixa laqueada **MERCADO DE FRETES** em ouro; placas de madeira com o caminhão (modelo e
  capacidade), o dinheiro e a Fama.
- Esquerda: placa de aço **QUADRO DE FRETES**. Cada contrato é uma **etiqueta de carga de papel** presa com tachinhas:
  desenho da carga, carga e peso, cidade › cidade, valor em número de painel, distância e prazo e o **carimbo vermelho**
  FRÁGIL / PESADA / PERECÍVEL. O que não dá para aceitar fica mais apagado com o motivo em tinta vermelha (BAÚ PEQUENO,
  RIVAL RECUSA...). Trechos com cadeado no fim, em vidro escuro, com a Fama que falta em LED vermelho.
- Direita: placa de aço com a **FOLHA DE FRETE** do contrato escolhido (papel com clipe, um pouco torto, carimbo, brasão
  do cenário, ORIGEM › DESTINO, distância, prazo, peso, VALOR) e o **ACEITAR em neon** (o único neon da tela; apagado
  quando não dá). Embaixo da folha: o que o tipo de carga faz na corrida, ou a fala do rival que recusa.
- Barra de baixo: VOLTAR e ATUALIZAR em teclas, a foto do chefe (igual) e o visor ÚLTIMO ENTREGUE.

**Mudança no jeito de aceitar (confirmar)**: antes cada linha tinha o seu ACEITAR rosa (1 toque). Agora **tocar numa
etiqueta escolhe** (a lâmpada verde acende e a folha muda) e o **ACEITAR** da folha aceita: 2 toques no celular/mouse.
No teclado/controle continua 1 tecla: as setas escolhem e Enter/A aceita direto.

**Para o Marco decidir**:
1. Aprovar o mercado novo (prints `depois/` lado a lado com os `antes/`). Dá para ler no celular?
2. Aceitar em 2 toques (etiqueta + ACEITAR neon) está bom, ou prefere 1 toque (um botão pequeno em cada etiqueta,
   aí a tela teria vários botões acesos)?
3. Brasões de **cidade** e **montanha**: hoje o litoral usa a onda e os outros dois usam a estrada. Quer 2 brasões novos?

Depois: Diário → Opções, uma por vez.

---

## T-333 — GARAGEM refeita com o kit (T-328 fase 2, tela 1 de 4) (2026-11-06) — A CONFERIR

**Como ver**: menu → GARAGEM. Sem mexer no seu perfil:
`godot --path game res://scenes/garage/garage.tscn -- --demo` (perfil de demonstração; também `--tab=model`,
`--preview=fb_wrap_lamps`, `--deco=paint`, `--tab=mech --cat=horn`, `--tab=repair --damage`, `--lang=en`,
`--reduce-ui-fx`). Prints em `docs/capturas_t333/antes/` e `docs/capturas_t333/depois/` (`pc_1920x1080_*`,
`pc_1366x768_*`, `celular_2400x1080_*`) e a garagem do editor de rivais em `docs/capturas_t333/depois/editor/`.

**O que mudou (só o visual; preços, peças, encaixes e botões são os mesmos)**:
- Topo: a marca "CD" e a faixa laqueada com **GARAGEM** em ouro; Dinheiro, Fama e Destaque em placas de madeira com os
  números de painel.
- Os 2 painéis são **placas de aço rebitadas**. Abas = teclas grossas com o brasão (caixa, estrela, velocímetro,
  chaves); a escolhida fica **afundada, com letras douradas e a lâmpada verde acesa**.
- Cartões das peças em vidro escuro: preço em número de painel; instalada = lâmpada verde no canto + "INSTALADA".
- Ficha da direita: a miniatura numa vitrine e uma **etiqueta de loja de papel presa por um clipe** com o nome e o
  PREÇO. Ao comprar e instalar, o **carimbo INSTALADA** bate na etiqueta. Dados e comparação num visor de LCD.
- **COMPRAR E INSTALAR** (e as outras ações principais) é o **neon** da tela: acende piscando ao escolher uma peça;
  fica apagado quando falta dinheiro ou Fama (o motivo aparece embaixo com a lâmpada vermelha).
- Pintura: amostras de laca de verdade (a escolhida com anel dourado e o visto); cores das luzes = lentes acesas.
- Barra de baixo: teclas em faixas de vidro, a vista atual com a lâmpada acesa; **NOITE é um interruptor de metal**.
- A tela entra com as placas deslizando dos lados (Opções > Gráficos > "Reduzir efeitos da interface": só aparecem).

**Para o Marco decidir**:
1. Aprovar a garagem nova (os prints `depois/` lado a lado com os `antes/`). Algo poluído demais? Dá para ler no celular?
2. **Brasões das subcategorias**: hoje só as 4 abas têm brasão; Frente, Teto, Lateral, Traseira, Rodas, Interior,
   Pintura, Luzes, Adesivos, Motor, Turbo, Escape, Extras e Buzina usam ícone de linha. Quer brasões próprios para
   elas (uns 12 desenhos novos no estilo da folha de brasões)?
3. Confirmar as escolhas da seção "Garagem refeita com o kit de UI (T-333)" do `docs/DECISOES.md` (brasão de cada aba,
   lâmpada verde = escolhido, carimbo INSTALADA, NOITE como interruptor).

Depois: Mercado de fretes → Diário → Opções, uma por vez.

---

## T-328 — UI com personalidade: Vitória/Derrota novas, kit e brasões (2026-11-06) — PRECISA APROVAR

**Como ver**: termine uma corrida (Campanha ou Fretes) ou, sem correr,
`godot --path game res://scenes/race/race3d.tscn -- --demo=result` (também `result_first`, `result_lose`,
`result_timeout`, `result_wreck`, `result_long`; `--lang=en` em inglês; `--reduce-ui-fx` com efeitos reduzidos).
Prints em `docs/capturas_t328/`: `pc_1920x1080_*`, `pc_1366x768_*`, `celular_2400x1080_*` (vitória, nota S, derrota,
tempo esgotado, zerado, muitos danos, nomes longos, inglês, "reduzir efeitos" e a entrada em 6 instantes `anim_*`).

**O que aprovar (nesta ordem)**:
1. `docs/capturas_t328/folha_marcas.png`: os 16 brasões (roda, moeda, estrela, relógio, carga, chaves, velocímetro,
   raio, onda, louro, anel rachado, estrada, engrenagem, livro, anel da marca, recibo), a marca curta "CD", o logo com
   reflexo e os selos de vitória/derrota. Algum desenho trocar?
2. A tela de **VITÓRIA** (`pc_1920x1080_vitoria.png`, `celular_2400x1080_vitoria.png`) e a de DERROTA. Gostou do
   aço/papel/neon? Algo poluído demais? Dá para ler no celular?
3. `docs/capturas_t328/folha_kit.png`: as peças do kit que vão para as outras telas (interruptor, teclas, carimbos...).
4. A direção escrita `docs/DIRECAO_UI.md` (paleta, 3 fontes, materiais) e a pergunta da seção 12: quer um botão
   GARAGEM na tela de resultado?

Depois da sua aprovação: Garagem → Mercado de fretes → Diário → Opções, uma por vez.

---

## T-310 — tela de resultado nova, pelo seu roteiro (2026-11-05) — A CONFERIR

**Como ver**: termine uma corrida (Campanha ou Fretes). A câmera vai devagar para a frente do seu caminhão (à esquerda)
e o painel entra pela direita: VITÓRIA/DERROTA, posição, selo da nota, NOVO RECORDE quando houver, os 5 grupos e o
CONTINUAR. Toque na tela para pular a animação; toque em CONTINUAR para sair. Sem correr:
`godot --path game res://scenes/race/race3d.tscn -- --demo=result` (também `result_first`, `result_lose`,
`result_timeout`, `result_zero`, `result_wreck`; `--time=night --rain` para noite com chuva).
Prints em `docs/capturas_t310/` (PC 1920x1080, 1600x900, 1366x768 e celular 2400x1080; vitória, derrota, nota S,
tempo esgotado, tudo zerado, muitos danos, a animação em 0,4 s / 1,2 s / 2,1 s e noite com chuva).

**O que olhar**: se o caminhão aparece bem à esquerda do painel; se dá para ler tudo no celular; se a animação está na
medida (nem lenta, nem exagerada). Empate: o jogo não tem (posições sempre diferentes).

---

## T-313. Campanha nova: capítulos, diálogo, chefe Ryū e mapa (2026-11-05) — A CONFERIR

Como ver: menu → **CAMPANHA**. Prints em `docs/capturas_t313/` (PC `pc_*`, celular `cel_*`, abertura do duelo em
`duelo_pc/`, `duelo_cel/`, `duelo_baixa/`; arte do caminhão em `arte_chefe_ryu.png`).

O que preciso que você decida ou confirme:

1. **Nome do chefe**: "Ryū" com o apelido "O Homem de Naniwa" (troca em `tools/gen_t313_campaign.py`, chaves
   `rival.boss_kanto.*`). O antigo "Imperador da Estrada" saiu (era o mesmo chefe, com o Rival1).
2. **Peça exclusiva do prêmio** (proposta): mural + traseira "Dragão de Naniwa" (destaque 46 e 26; não estão na loja).
   Outras opções: (a) só o mural; (b) uma peça 3D nova exagerada (precisa de modelagem); (c) uma cor de neon exclusiva.
3. **Prêmios e Fama exigida por etapa** e a **força do chefe** por dificuldade: tabela em `docs/BALANCEAMENTO.md` (T-313).
4. **Falas** do diálogo (escritas por mim, pt-BR e inglês) e as vozes que tocam junto (falas de voz que já existem).
5. **Retratos**: o Ryū tem 3 expressões renderizadas do Rival1 (cabeça e luz mudam; o rosto do modelo não tem
   expressão própria) com um cigarro aceso só no retrato. Faltam no modelo a **cicatriz**, a **calça cargo bordada** e as
   **botas**: precisam de um modelo/ficha nova sua (a pasta `docs/Referencias/chefe_01/` só tem o Rival1). Os outros
   rivais usam o piloto desenhado com 3 rostos.
6. **Campanha separada dos Fretes**: vencer um frete não avança mais a Campanha (antes avançava). Quem já tinha vencido
   trechos na Campanha antiga continua com eles vencidos.

## T-316 — cigarro aceso do chefe Ryū (2026-11-05) — A CONFERIR

Conferir o cigarro aceso do Ryū: prints em `docs/capturas_t316/` (`perto_pc_front.png`, `campanha_pc_chefe_furioso.png`, `duelo_pc_figura_3x.png`). Dizer se quer um plano de câmera mais perto do rosto dele na abertura do duelo (hoje o cigarro é um pontinho laranja ali).
**Atualizado pela T-324** (retrato estourado): os prints da Campanha da T-316 mostram a luz ANTIGA; confira os novos na T-324 abaixo.

## T-325 — câmera de dentro da cabine (1ª pessoa) (2026-11-06) — A CONFERIR

Pedido: "câmera dentro do caminhão, jogar em primeira pessoa, com TUDO: volante, mãos, painel, espelhos, para-brisa e
balanço da cabine; alternável com a câmera atual".

1. **PC**: comece qualquer corrida e aperte **F** (ou clique no botão do **volante**, ao lado do ícone de câmera no canto
   de cima à esquerda). Você vai para o banco do motorista (volante à direita, como no Japão). Aperte F de novo, ou **C**,
   para voltar para a câmera de fora. O jogo lembra a última escolha na próxima corrida.
   - Troque de faixa (A/D): o volante gira e as mãos (luvas brancas) giram junto; nas curvas ele acompanha a estrada.
   - Acelere: ao trocar de marcha a mão esquerda vai até o câmbio e volta.
   - O painel: velocímetro e conta-giros de verdade, turbo, temperatura (sobe se o motor estiver batido), ar do freio
     (cai nas freadas fortes), combustível (a simulação não tem combustível: ele desce conforme a rota avança), setas
     piscando no ritmo do pisca, farol aceso à noite/túnel, luz do Passing.
   - **Q** e **E** viram a cabeça para a janela e o espelho de cada lado; **X** olha para trás por fora; **R** liga e
     desliga os espelhos (desligados mostram só um reflexo falso).
   - Bata em alguém: a cabine treme; nas curvas e freadas a cabeça balança. Se enjoar: Opções > Gráficos > "Balanço da
     cabine" = Suave ou Parado ("Reduzir tremor" também deixa no máximo Suave).
2. **Decoração de dentro**: na Garagem > DECORAÇÃO > FRENTE > interior, instale **capitonê**, **cortina** ou **lustre**
   (um por vez) e veja de dentro: estofado bordô com botões e neon rosa / cortina vermelha com franja dourada no alto do
   para-brisa / lustre de cristal balançando. Sem peça = cabine de fábrica. Troque também a **cabine** (americana tem o
   capô comprido na frente e relógios creme; HAYATE tem painel grafite).
3. **Celular** (APK novo): o botão do volante fica ao lado do ícone de câmera; os botões de toque continuam por cima.
   Teste em qualidade Média e Alta e diga se o FPS caiu (no PC ficou até mais leve que a câmera de fora).
4. **Abertura do duelo e chegada**: com a câmera de dentro ligada, a abertura, o alinhamento, a contagem e o corte de
   chegada continuam iguais (câmera de fora); a cabine entra quando a corrida começa.
5. **Prints**: `docs/capturas_t325/` (PC 1920x1080 e celular 2400x1080): `pc_<cabine>_<interior>_<dia|noite>.png`,
   `_dir`/`_esq` = olhando para o lado, `_curva` = volante virado na montanha, `_fora` = a câmera de fora para comparar,
   `pc_chata_cortina_noite_abertura_1/2/3.png` = abertura do duelo / contagem / já dentro; `cel_*` = celular.
6. **Decidir** (se quiser): luvas brancas e manga azul-marinho (dá para trocar de cor); manopla de cristal e emblema
   dourado quando há peça de interior; o balanço "Normal" está forte demais ou fraco demais?
7. **Decidir (celular)**: no celular o HUD (velocímetro grande, faixa de status, botões de toque) fica por cima do volante
   e do painel (`docs/capturas_t325/folha_cel.png`). Proposta: dentro da cabine, no celular, esconder o velocímetro
   grande do HUD (o do painel já mostra a velocidade) e baixar a faixa de status. Não fiz sem a sua palavra.

## T-324 — retrato do Ryū sem "luz na cara", cigarro aparecendo (2026-11-06) — A CONFERIR

Pedido: "a imagem do personagem está muito estourada, parece que está com luz na cara dele, nem dá para ver o cigarro".
O que mudou: só a LUZ dos 4 retratos (mesma pose, mesmas 3 expressões, mesmo cigarro, mesmas cores: quente /
vermelha por baixo / dourada + a contraluz ciano). A luz principal agora vem do alto e do outro lado do rosto (luz de
retrato de cinema), mais fraca; o lado do rosto perto da câmera fica na meia-sombra, então o cigarro branco e a brasa
laranja aparecem. A brasa ficou laranja de verdade (antes saía amarelo-branca), ilumina de leve os lábios, e a fumaça
sobe para o lado, longe do rosto. O tom "confiante" do quadro de diálogo não clareia mais o retrato.

1. **PC**: menu → **CAMPANHA**: a foto "CHEFE DA REGIÃO" à esquerda e a carinha dele no mapa já usam a luz nova. O
   diálogo do Ryū só aparece na etapa do chefe (depois das 3 etapas). Para ver direto, sem jogar as 3, rode no Git Bash,
   na pasta do projeto:
   `/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe --path game res://scenes/menu/main_menu.tscn -- --screen=campaign --campaign-demo=chefe --campaign-dialog=intro`
   (abre a Campanha já no chefe com o diálogo; clique para passar as falas: provocando → furioso → confiante; não mexe
   no seu perfil). Tem que dar para ver o cigarro na boca, a brasa laranja e a fumaça subindo.
2. **Celular** (APK novo): menu → CAMPANHA, a foto e a carinha do chefe; o diálogo dele quando chegar na etapa do chefe.
3. **Antes × depois**: `docs/capturas_t324/rosto_pc_provocando_antes_depois.png`, `rosto_pc_furioso_antes_depois.png`,
   `rosto_pc_confiante_antes_depois.png` e os mesmos `rosto_cel_*` do celular (esquerda = antes, direita = agora); telas inteiras em `docs/capturas_t324/antes/`
   e `docs/capturas_t324/depois/` (`campanha_pc_*`, `campanha_cel_*`), folha dos 4 retratos `depois/retratos_fundo_escuro.png`.
4. **Variações** (se quiser outra luz): `docs/capturas_t324/variacoes_luz.png`: 4 quadros do "confiante" e depois 4 do
   "provocando", sempre na ordem antes | **escolhida (no jogo)** | "ampla" = luz do lado da câmera (mais clara, parecida
   com a antiga sem estourar) | "forte" = mais contraste. Se preferir outra, é só dizer o nome.
5. O 3D da abertura do duelo não mudou: lá o rosto não estourava (`docs/capturas_t324/depois/perto_pc_q34.png`).

## T-329 — prédio grande e garagem nova no menu (2026-11-06) — A CONFERIR

(Etapa 2 da T-323, pedido: "pode criar prédio grande e colocar a garagem nova".)

**Como ver**: abra o jogo. Na tela inicial, atrás da casinha de Fretes, aparece o **prédio grande** da transportadora
丸八運輸 com as faixas de janelas acesas (umas quentes, outras de luz fria, algumas com persiana, algumas apagadas) e o
letreiro luminoso no telhado. Passe o foco para **GARAGEM**: a câmera vai até a **garagem nova** (o galpão de chapa com 2
portas de enrolar); as duas portas sobem e aparece a oficina acesa: elevador amarelo, armários vermelhos, painel de
ferramentas, estantes com caixas, pneus, compressor e, no fundo, um para-choque cromado e uma barra de luzes à venda e
o quadro 安全第一. Saia do foco: as portas descem. Em FRETES o prédio aparece atrás da casinha.
Prints: `docs/capturas_t329/antes/` × `docs/capturas_t329/depois/` (`pc_*`, `cel_*`, `baixa_*`; cenas `inicio`,
`garagem`, `garagem_fechada`, `fretes`, `campanha`, `visao`).

Passos de teste:
1. PC: tela inicial (prédio ao fundo); GARAGEM (portas sobem, oficina acesa); voltar; FRETES (prédio atrás da casinha).
2. Celular (qualidade Média): o mesmo; conferir se o menu continua leve.
3. Opções > Gráficos > Baixa: o prédio só com as janelas (sem a luz da fachada), o resto igual.

Decisões para o Marco (escolhas do Claude):
1. **Lugar do prédio**: atrás da casinha de Fretes (o protótipo T-315 punha atrás do drive-in, mas lá as janelas ficavam
   bem atrás do neon ドライブイン e apagavam o letreiro). Manter?
2. **Nome no prédio**: 丸八運輸 (a mesma transportadora fictícia da casinha), letreiro branco com letra azul. Manter?
3. **Garagem**: galpão limpo (versão "without dirt" do pacote) com a oficina por dentro e o letreiro 整備工場 dourado.
   Quer o galpão mais sujo/enferrujado, ou um caminhão parado lá dentro (custa mais no celular)?

---

## T-323 — casinha de Fretes e mesa do mapa (2026-11-06) — A CONFERIR

(Resolve a T-315: licença dos 4 pacotes e a linha do `.gitignore` liberadas pelo Marco.)

**Como ver**: abra o jogo. No menu, passe o foco (setas, mouse ou toque) para **FRETES**: a câmera vai até a casinha
de chapa com o letreiro 運送受付 aceso; o atendente vira a cabeça para você e acena. Entre em FRETES: ele faz uma
reverência atrás do mercado. Passe o foco para **CAMPANHA**: a câmera vai para a mesa do terraço com o mapa de papel de
Kantō (estradas da Campanha a caneta vermelha, a do chefe em azul), cinzeiro com fumaça e, atrás do vidro, as estantes
da loja cheias de caixas. Prints: `docs/capturas_t323/antes/` × `docs/capturas_t323/depois/` (`pc_*`, `cel_*`, `baixa_*`).

Passos de teste:
1. PC: FRETES, esperar 2 s (aceno); CAMPANHA (mesa e estantes); voltar para o caminhão.
2. Celular (qualidade Média): o mesmo; conferir se o atendente aparece bem na janela e se nada pesa.
3. Opções > Gráficos > Baixa: sem fumaça do cigarro, o resto igual.

Decisões para o Marco (escolhas do Claude, seguindo a ★ da T-315):
1. **Aspecto**: posto limpo e usado, nas cores da cena (não o enferrujado dos pacotes). Manter?
2. **Atendente**: jaqueta azul de transportadora, boné escuro, aceno + reverência. Manter?
3. **Galpão "Warehouse" e prédio "IBuilding49"**: não entraram (peso; 8K de textura). Querem numa etapa 2? → FEITO na T-329 (acima).

---

## T-321 combo na corrida (2026-11-06) — A CONFERIR

**Como ver**: o COMBO fica no canto direito, logo abaixo dos relógios. Cada ultrapassagem rente (e passar outro caminhão)
soma pontos; o número dourado sobe com um estalo de madeira a cada ponto (o tom sobe com a sequência). Em x5, x10,
x15... aparecem brilho, gongo e vibração. Batida zera o combo; de x3 para cima aparece COMBO PERDIDO. Passar o rival da
rota ou passar muito rente dá a pausa dramática (a tela congela um instante e a câmera fica lenta).

Passos de teste:
1. **PC** (Corrida rápida ou Campanha, 1920x1080): ultrapasse carros rente e veja o COMBO subir à direita. Chegue a x5
   (brilho e gongo). Bata de propósito: o combo zera. Passe o rival da rota: tem que aparecer a pausa dramática.
2. **Celular** (mesmo roteiro): o mesmo do PC, e mais a vibração a cada ultrapassagem rente e em x5. No PC não vibra.
3. **Opções**: em Configurações > Gráficos, veja "Combo de estilo na tela da corrida" e "Pausa dramática" (ligue e
   desligue cada um e corra um trecho). Em Configurações > Controles, veja "Vibração" (celular).

Prints em `docs/capturas_t321/`: `pc_x5.png`, `pc_x10.png`, `pc_x10_en.png` (inglês), `cel_x5.png`, `cel_x10.png`,
`cel_x5_noite.png`; e `raw/` (capturas brutas).

**Decisões para o Marco**:
1. Aprovar os números da seção "Combo de estilo, pausa dramática e vibração" de `docs/BALANCEAMENTO.md` (pontos por ação,
   120 ¥ por ponto com teto de 6.000 ¥ só na vitória, duração da pausa e da vibração). Hoje são PROPOSTA.
2. O estalo de madeira a cada ponto do combo cansa? (sim / não / diminuir / trocar o som).

---

## T-314 Editor de rivais (2026-11-06) — A CONFERIR

**Como ver** (no PC, com o Godot):
1. Abra o terminal na pasta do projeto e rode `godot --path game -- --creator`: abre a tela **RIVAIS**.
2. Clique em **Ryū**, role até "Os 3 níveis", toque em **EDITAR NA GARAGEM** no Nível 2 e troque uma peça em
   **DECORAÇÃO**: os números mudam. **FICHA** ou **Esc** volta.
3. **Teste rápido**: escolha rota, hora e nível e toque em **TESTAR CORRIDA**; **CONTINUAR** volta ao editor.
4. **Congelar rivais**: gera `docs/REPORT_RIVAIS.md`. Sem tela: `godot --headless --path game -s res://tools_dev/freeze_rivals_t314.gd`.

Detalhes e o que cada botão faz: `docs/EDITOR_RIVAIS.md`.

**Decisões pendentes**:
1. **Código do Modo Criador**: o Marco define na 1ª vez; só o hash é guardado.
2. **Encontro**: conta no fim da corrida (vitória ou derrota).
3. **Encaixes obrigatórios no validador**: para-choque dianteiro e traseiro.
4. **Grade do Ryū**: `grille_panel_neon` é de cabine plana, e ele usa cabine JAC; os níveis dele ficam "incompletos" até trocar a grade ou a cabine.
5. **Agressividade**: gravada, mas a IA ainda usa só a dificuldade.
6. **Comparação lado a lado**: só em números.
7. **Pátio do menu e cor da faixa do duelo**: usam o caminhão antigo do RivalDef.
8. **Níveis 2 e 3**: são cópias do 1; quem monta é o Marco.

---

## T-375: rivais com 2 níveis e vozes (2026-11-12) — A CONFERIR

**Como ver** (no PC, com o Godot):
1. **Voz de um rival**: rode `godot --path game -- --creator`, clique em **Trovão Rosa**, role até a voz, clique em **Ouvir** e veja a legenda. Abra **"Falas desta voz"** e clique em **▶**. Mexa no **"Volume do editor"**.
2. **Banco de vozes**: clique no ícone de alto-falante (**Banco de vozes**). O bloco amarelo lista os chefes com voz provisória. As vozes de chefe aparecem em cinza, com "provisória, aguardando o Marco". Clique em **Ouvir** nelas: deve mostrar "sem áudio ainda".
3. **Fases**: abra a aba **Fases** e clique em **Voz** na fase 1.1: toca o **Ryū**.
4. **Níveis do caminhão**: na ficha do **Ryū**, veja "Os 2 níveis do caminhão": o **Nível 1** está vazio e o **Nível 2** está pronto.

Prints em `docs/capturas_t375/`: `banco_de_vozes.png`, `fases_voz.png`, `ficha_niveis.png`, `ficha_rival_voz.png`, `ficha_voz_ouvir.png`, `voz_tocando_legenda.png`.

Detalhes: `docs/EDITOR_RIVAIS.md`, `docs/AUDIO_VOZES.md` e `docs/REPORT_RIVAIS.md`.

---

## T-373 — A DECIDIR/CONFERIR (auditoria das peças, 2026-11-12)

Eu medi as 297 peças do jogo nas 7 cabines e não mexi em nada. Três perguntas precisam da sua resposta.
Detalhes: `docs/AUDITORIA_PECAS.md` (seção 6).

**Decisão 1 — peças clássicas (23).** São as peças antigas que usam um ponto fixo do modelo e têm tamanho de uma cabine só.
Entre elas estão o para-choque de fábrica (`fb_basic`) e o para-choque traseiro de fábrica (`rb_basic`), que vêm em todo caminhão novo.
Escolha uma:
- **(a)** Tirar da loja as que já têm substituta melhor (saias, degraus, viseiras, escapamento e neon antigos). Quem já comprou
  recebe o dinheiro de volta. Troca a peça de fábrica por uma da oficina. É rápido e limpo, mas mexe na economia do jogador.
- **(b)** Refazer cada uma como peça da oficina, com o encaixe medido em cada cabine, mantendo os nomes (ids). Quem comprou continua com ela.
  Não mexe no que o jogador tem, mas são cerca de 17 modelos para refazer.

**Decisão 2 — neon de chão (T-291).** O tubo de neon embaixo do caminhão fica solto, 8 a 12 cm abaixo do chassi, sem suporte.
Só aparece com a câmera baixa. Escolha uma:
- **(a)** Aceitar: é luz, parece que flutua.
- **(b)** Subir até o chassi.

**Decisão 3 — canhões do deque e placa `csign_classic`.** Os canhões do deque são pequenos (menos da metade da largura da cabine),
e a placa `csign_classic` é menor que as outras placas do teto. Escolha uma:
- **(a)** De propósito, pode ficar assim.
- **(b)** Aumentar.

**Como ver os dois problemas principais (no PC, pela pasta de imagens):**

1. Abra o Explorer e vá para a pasta `D:\DEV\dekotora-legends\dekotora-legends\docs\capturas\pecas\`.
2. Dê dois cliques em **`problemas_dia_4.png`**. Você deve ver a caminhonete **HAYATE** (a larga, de lado) com os
   **para-choques baixos soltos**: eles ficam no ar, à frente e embaixo do para-choque de fábrica, com uma folga maior que 4 cm.
3. Dê dois cliques em **`problemas_dia_7.png`**. Você deve ver a **cabine americana** com a **viseira clássica no ar**
   (`visor_basic` e `visor_gold_lights`): uma barra solta acima do para-brisa, com folga maior que 4 cm e mais larga que a cabine.
4. Para ler o nome de cada peça de uma imagem, abra `docs/capturas/pecas/LEGENDA.md` e procure o nome do arquivo (ex.: `## problemas_dia_4.png`).

O que pode dar errado: se a imagem abrir pequena demais, use o zoom do visualizador. Não apague nenhuma imagem desta pasta.

---

## T-381 — A CONFERIR e A DECIDIR (correções de encaixe das peças, 2026-11-13)

As correções de encaixe já estão no jogo (sem mudar modelo, preço ou forma de obter peça). Detalhes: `docs/AUDITORIA_PECAS.md`, seções 8.1 e 8.8.
Imagens antes/depois: `docs/capturas/pecas/t381/` (seção 8.7).

**Conferir no jogo (Garagem → MODELO):**

1. Cabine **HAYATE** (larga ou quad) → FRENTE → para-choque baixo (ex.: leque): ele fica colado no para-choque de fábrica,
   sem os 2 suportes de reboque aparecendo por cima.
2. Carga **Baú de alumínio** (ou Leve, Caçamba, Tanque) → LATERAIS → para-lamas: o arco aparece inteiro por fora da caixa preta
   de fábrica, nos dois eixos.
3. Cabine **Curta** ou **Canter** → escapamento alto: encostado na quina da frente da carga (não fica mais no ar).
4. Cabine **chata** → FRENTE → extensão do para-choque + PLACA da frente: a placa fica na frente da extensão.

**Decidir (seção 8.6 do relatório; o estado atual não mudou):**

1. **Peças clássicas (23)**: continuam sem mudança e fora da conferência automática. Escolha as opções (a) ou (b) da
   **Decisão 1** da seção T-373 acima.
2. **Neon de chão T-291**: agora fica 5 a 8 cm solto embaixo do chassi (antes 8 a 12 cm). Escolha as opções (a) ou (b) da
   **Decisão 2** da seção T-373 acima.
3. **Canhões do deque e `csign_classic`** (pequenos): sem mudança. Escolha as opções (a) ou (b) da **Decisão 3** da seção T-373 acima.

O que pode dar errado: se o para-choque da HAYATE aparecer com um pedaço escondido, anote a cabine e a peça e mande para o coordenador.

## T-380 — conferir (2026-11-13)

Prints: `docs/capturas_t380/selecao_pc.png` (1920x1080) e `docs/capturas_t380/selecao_cel.png` (2400x1080). Abri os dois.

O que eu vi:
- **Ficha da fase (lado direito), PC e celular**: título, "Cidade · entardecer · Caminhão nível 1", duração 4:05, "Prêmio da 1ª vitória: 36.000 ¥ · +15 Fama" e a frase do chefe aparecem inteiros, sem corte e dentro da ficha.
- **Card 01 "Serra de Hakone à noite", PC**: o título está coberto pela linha de desempenho ("FPS 74 | 13.4 ms ... menu_principal ultra | corrida"). Dá para ler só "...kone à noite"; o começo do nome fica escondido.
- **Card 01, PC e celular**: a linha de detalhe "Caminhão nível 1 · Melhor ..." aparece cortada com reticências. Não dá para ver o que vem depois de "Melhor".
- **Card 04 "Descida da serra d...", PC e celular**: aparece pela metade na borda de baixo da lista. Parece a área de rolagem, não sei se é corte de texto.
- **Celular**: a linha de desempenho passa por cima do topo do card 01 (sobre o número "01"), sem cobrir o nome.
- **Cadeados e ícones** (Costa de Shōnan "Vença a fase 2", ícone de chuva, ícone de hora) estão legíveis.

Pergunta para o Marco: a linha de FPS aparece nas duas capturas. Se for o medidor de teste (modo de teste), não é a tela final. Se estiver no build normal, precisa ser escondida antes de entregar.

Consegui abrir as duas imagens.

## T-380 — A DECIDIR

Uma linha por decisão, com o arquivo onde se troca.

- **a) Nomes das fases 6 a 10 (propostos)**: `tools/campaign_story_t380.py`, bloco `STAGE_NAMES`, linhas 387 a 391 (f06 a f10). Propostos: f06 "Serra de Hakone · Revanche ao entardecer"; f07 "Costa de Shōnan · Revanche ao sol"; f08 "Viaduto de Tóquio · Revanche na tempestade"; f09 "Descida da serra · Revanche à meia-noite"; f10 "Costa de Shōnan · Revanche na chuva". Cada uma tem a versão em inglês na mesma linha. Depois de trocar, os dados da campanha precisam ser regerados (comando exato não confirmado nesta conferência; pedir ao coordenador).
- **b) Música da fase 3 é provisória** (é o mesmo arquivo da música 1 da fase 1): trocar a linha `f03` em `tools/musicas.csv` (linha 4) e o aviso `PROVISÓRIA` em `tools/campaign_story_t380.py` (linha 421). Depois rodar `bash tools/recalibrar_tudo.sh` na raiz do projeto (Git Bash).
- **c) Apelido "Queixa" (provavelmente "Gueixa")**: `tools/campaign_story_t380.py`, linhas 410 e 416 ("Miyuki Kanzaki - Queixa"). Também aparece em `tools/musicas.csv` (linhas 6 e 11, coluna pasta_origem), em `docs/INVENTARIO_PERSONAGENS_2026-11.md` (linha 47) e em `docs/STATUS.md` (linha 122). Na seção T-339 você escreveu "Gueixa" (baú rosa). A pasta real no seu disco não foi aberta, então não sei qual nome ela tem.
- **d) Fama e prêmios das fases 6 a 10 (propostos)**: `tools/campaign_story_t380.py`, nas linhas de cada fase (f06 linha 184, f07 linha 211, f08 linha 238, f09 linha 264, f10 linha 291). Chave `fame` (fama para liberar): 100, 105, 110, 115, 120. Chave `money` (prêmio em ¥): 76.000, 80.000, 84.000, 88.000, 90.000. No mesmo bloco há a chave `fame_rw` (fama ganha na vitória): 30, 32, 34, 36, 38. Não estava na pergunta, mas é o mesmo bloco.
- **e) Fase vencida pode ser corrida de novo na seleção, sem prêmio**: é regra de código, não linha de dado. Não há arquivo para trocar. Responda: fica assim (sim) ou a fase vencida volta a ficar bloqueada (não).

## T-386 — A CONFERIR (neon de chão, canhões do deque e placa clássica; continuação da T-381, 2026-11-13)

Suas respostas às decisões 2 e 3 da auditoria já estão no jogo. A decisão 1 (peças clássicas) **não foi mexida**.
Detalhes e números: `docs/AUDITORIA_PECAS.md`, seção 9. Imagens antes/depois (PC): `docs/capturas/pecas/t386/`.

**Ver as imagens (sem abrir o jogo):** abra no Explorer a pasta `D:\DEV\dekotora-legends\dekotora-legends\docs\capturas\pecas\t386\`
e compare os pares `..._antes.png` e `..._depois.png`:
- `neon_chata_perto` e `neon_chata_baixo`: o neon agora fica colado embaixo da carroceria (antes ficava na altura do meio da roda,
  solto); a mancha de luz no chão continua.
- `canhoes_chata_frente` e `canhoes_americana_frente`: os 2 canhões afastados, um em cada canto do teto.
- `csign_classic_q34`: a placa clássica maior (compare com `csign_neon_q34_referencia.png`).

**Conferir no jogo (Garagem → MODELO):**
1. Cabine **chata**, carga **baú** → LATERAL → Neon de chão (qualquer um dos 4 novos, ex.: "Neon de chão contínuo") → câmera baixa, de lado: o neon fica colado
   embaixo da carroceria, sem vão, e a luz aparece no chão. Repita no **Canter** (dos dois lados).
2. LATERAL → saia **"Saia cromada"** (clássica) junto com o neon: o neon não pode atravessar a saia.
3. TETO → Deque frontal → **"Par de canhões de luz redondos"** (ou quadrados, longos, "Bateria de 5 canhões"): os canhões ficam um em cada canto do
   teto, mais afastados que antes. Na **americana** ficam mais juntos (o teto é curto: o mesmo tamanho dos outros deques ali).
4. Canhões + uma caixa em cima (deque de 2 níveis): a caixa continua apoiada nos canhões.
5. Carga **baú** → TETO → Placas do teto da carga → **"Andon clássico"**: a placa ficou maior, perto do tamanho das outras placas do teto.

**O que mudou de propósito e pode estranhar:** o neon ficou mais curto perto das rodas (em média 23%; na carga **Leve** é onde mais
encurta), porque ali o para-lama de fábrica desce e o neon para antes dele. Se preferir o neon comprido, a alternativa é deixá-lo
mais baixo (volta a ficar solto embaixo); diga ao coordenador.

O que pode dar errado: se o neon aparecer atravessando alguma peça (saia, degrau, escada), anote a cabine, a carga e a peça e mande.

## T-382 — A CONFERIR e A DECIDIR (tetos raros do deque frontal, 2026-11-13)

Três tetos novos do **deque frontal**: **torii dourado**, **leque de ondas** e **pagode**. Eles **não aparecem na loja**: ficam só
no editor de rivais, já "possuídos". Detalhes e números: `docs/AUDITORIA_PECAS.md`, seção 10.
Imagens (dia e noite, 4 ângulos, as 7 cabines, dano e quadros da animação): `docs/capturas/pecas/t382/` (legenda em `t382/LEGENDA.md`).

**Conferir no jogo (PC):**
1. Modo Criador → escolha um rival → **EDITAR NA GARAGEM**.
2. **DECORAÇÃO** → **TETO** → **Deque frontal**.
3. Devem aparecer 3 tetos com **moldura neon** e a etiqueta **POSSUI**. Toque em cada um para ver a prévia e a descrição.
4. Ligue **NOITE** para ver as luzes animadas: o torii com a onda de um lado ao outro; o leque com as bordas acendendo uma a uma;
   o pagode com cada andar na sua cor e fase.
5. Saia do editor e veja a garagem normal e a loja: os três **não aparecem**.

**Pendências para o Marco (A DECIDIR):**
- (a) **Moldura neon**: hoje vale para TODA peça rara, inclusive as 37 que já estão à venda (`GarageCards.NEON_RARITIES`). Quer só
  nas peças fora da loja, ou em todas as raras?
- (b) **Qual chefe recebe cada teto**: o campo `rival_exclusive` está vazio nas três. Diga o chefe de cada uma.
- (c) **Preço e como obter**, quando a economia descongelar. Hoje: preço 0, sem destaque, sem Fama e sem forma de obter.
- (d) **Meshy não usado**: os modelos foram feitos por script no Blender, sem gerador de modelo externo.

**Achados de passagem (não são destas peças, não foram mexidos; vão para a auditoria das peças):**
- `horn_ship` × `visor_v_band` no **Canter**: entram 4,8 cm uma na outra.
- `wall_anime_neon` na **americana** e no **longo**: a chapa atravessa 1 mm (cruza 56 arestas).

## T-389 — A CONFERIR e A DECIDIR (peças clássicas saíram da loja: sua escolha (a) da Decisão 1, 2026-11-13)

Tirei da loja 11 peças clássicas que já têm uma versão melhor da oficina. Ninguém perde nada: quem tinha recebe o preço
cheio de volta, e a peça montada no caminhão vira a versão da oficina (de graça). Os modelos não foram apagados.
Detalhes e a lista das 23: `docs/AUDITORIA_PECAS.md`, seção 11.

**Saíram da loja** (e o que entra no lugar): para-choque americano → cromado liso; grade cromada americana → radiador cromado
(na americana); grade com moldura → barras cromadas com LED; para-sol cromado com lanternas → viseira cromada em V;
quebra-sol simples → viseira de 1 linha; quebra-sol com luzes → viseira com 8 lanternas; saia cromada e estrutura lateral
cromada → trilhos cromados; saia com barra de luz → neon de 2 linhas; neon de chão antigo → neon de chão contínuo;
escapamentos altos cromados → chaminé dupla com ponta neon.

**Conferir no jogo (PC):**

1. Abra o jogo e vá à **Garagem**. Olhe o para-choque da frente do seu caminhão: agora é o **para-choque simples no modelo
   novo** (igual ao "Cromado liso", encaixado certinho na cabine). O preço, o peso e o nome continuam os mesmos.
2. Toque em **DECORAÇÃO → PEÇAS → TETO → Viseira**: as viseiras "Quebra-sol simples", "Quebra-sol com luzes" e "Para-sol
   cromado com lanternas" **não aparecem mais**. Faça o mesmo em **LATERAIS → Saias laterais**, **Neon de chão** e
   **Escapamentos altos**, e em **FRENTE → Para-choque frontal** e **Grade**: as clássicas sumiram, as da oficina continuam.
3. **Degraus** continua na lista de LATERAIS, com os 5 degraus de antes (eles ficaram; veja "Decidir" abaixo).
4. O seu save do PC não tinha nenhuma das 11 peças, então **não aparece aviso de reembolso**. Em um save que tinha, a
   garagem mostra uma vez, embaixo: "As peças clássicas montadas viraram a versão da oficina (N). Peças clássicas saíram da
   loja: devolvemos o preço cheio, X ¥."
5. Se algo der errado com o save, a cópia de antes está em
   `%APPDATA%\Godot\app_userdata\Kaido Bakuso\backups\t389_2026-11-13\profile.json` (feche o jogo e copie por cima do
   `profile.json` da pasta `Kaido Bakuso`).

**Decidir (nada foi mudado nisto):**

1. **Degraus clássicos (5)**: não existe degrau da oficina (a escada é outra peça, e as duas podem ficar juntas). Escolha:
   (a) deixar como estão; (b) tirar da loja mesmo assim (com reembolso; o item "Degraus" some da garagem); (c) refazer como
   peças da oficina (trabalho de Blender).
2. **Rodas e calotas clássicas (6)**: estão aceitáveis. Escolha: (a) deixar; (b) tirar da loja (só há 3 calotas da oficina e
   nenhuma roda inteira para pôr no lugar).
3. **Para-choque de fábrica**: eu mantive o `fb_basic` com o mesmo preço e peso e só troquei o modelo pelo do "Cromado liso".
   Ele ficou com a mesma cara do "Cromado liso" (que custa ¥36.000 e é mais forte). Está bom assim, ou prefere outro modelo da
   oficina para o caminhão novo?
4. **Presente**: quem tinha uma clássica montada recebe o dinheiro de volta **e** a peça da oficina de graça. Confirma?

O que pode dar errado: se um caminhão salvo (modelo salvo ou de outra cabine/carga) aparecer sem uma peça, anote qual era e
mande para o coordenador; a cópia do save de antes da troca fica em `...\Kaido Bakuso\backups\t389\`.

## T-397 — A CONFERIR (pinturas do caminhão da Reika Nakamura + pintura de chefe só na 2ª vitória, 2026-11-14)

**O que entrou:** as suas 4 imagens viraram 3 peças (o Mural é uma peça só, com um desenho em cada lado):
"Nakamura · Gatos de pelúcia (laterais)", "Nakamura · Ursinho do torii (traseira)" e "Nakamura · Ursinho da caveira (teto)".
Lado esquerdo = `gothic_cat_left`, lado direito = `gothic_cat_right`, sem espelhar e sem cortar. Pela sua regra, são
**lendárias** e só ficam liberadas depois de vencer a Reika **pela 2ª vez** (fase 2 e a revanche, fase 8). Prints em
`docs/capturas_t397/` (caminhão de dia e de noite, garagem destravada e travada).

**Conferir as imagens:** abra `docs/capturas_t397/caminhao_dia.png` e `caminhao_noite.png` (lado esquerdo, direito,
traseira e teto) e `garagem_dia.png`, `garagem_noite.png`, `garagem_travada.png`.

**Montar o caminhão da Reika (editor de rivais):**

1. Abra o jogo, ligue o **Modo Criador** e entre no **editor de rivais**. Escolha **Reika Nakamura** e o nível que quer montar.
2. Na garagem do rival, vá em **DECORAÇÃO → PEÇAS → LATERAIS → Mural**. Toque no filtro **WALLPAPERS** (ou TODOS) e
   escolha **"Nakamura · Gatos de pelúcia (laterais)"**. No editor ela aparece liberada (lá você tem todas as peças).
3. **TRASEIRA → Pintura da traseira** → "Nakamura · Ursinho do torii (traseira)".
4. **TETO → Pintura do teto** → "Nakamura · Ursinho da caveira (teto)" (o teto só aparece em baú fechado).
5. Salve o nível como sempre. Gire o caminhão para ver os dois lados.

**Na garagem normal (jogador):** as 3 aparecem nos mesmos lugares, com cadeado e "Vença Reika Nakamura pela 2ª vez". Com o
**Modo de teste** (Opções > Avançado) elas ficam liberadas para você experimentar no seu caminhão.

**Mudança que vale para todos os chefes (sua regra):** pintura de chefe = lendária, liberada na 2ª vitória. Por isso as 5
pinturas do **Daigo** (Dragão de Naniwa e as 3 da T-337) agora vêm na **revanche (fase 6)**, não mais na fase 1. Quem já as
tinha continua com elas. Renji e Daichi (um encontro só): 1 vitória, como você decidiu.

**Decidir (proposta):**

1. **Valores** das 3 da Reika (vêm de graça; o valor conta para revenda e o Destaque no caminhão): mural ¥60.000 / +46,
   traseira ¥30.000 / +26, teto ¥24.000 / +20 (iguais às lendárias do Daigo). Confirma?
2. **Lado direito**: o gato da imagem da direita olha para a traseira do caminhão (como desenhado; nos outros murais o
   rosto olha para a frente). Deixei como você mandou (sem espelhar). Se quiser, dá para espelhar só esse lado.
3. **Filtro**: estão no grupo Wallpapers com o nome começando por "Reika ·". Quer um filtro próprio para pinturas de
   chefe (mais uma tecla na barra TODOS / PINTURAS / WALLPAPERS)?

O que pode dar errado: se uma pintura não aparecer no editor de rivais, confira se a carga é baú fechado (caçamba e
graneleira não têm teto). Para ver no celular é preciso um APK novo (+1,7 MB).

## T-393 — A CONFERIR e A DECIDIR (retratos sem fundo e vozes na pasta de cada personagem, 2026-11-14)

**Retratos sem fundo (feito).** Todas as imagens de personagem perderam o fundo cinza: ao lado de cada original em
`docs/Personagens/` há agora `<nome>_semfundo.png` (55 arquivos, mesmo tamanho; os originais não mudaram). No jogo, os 45
retratos de `game/assets/ui/portraits/` foram trocados pelos sem fundo (mesmos nomes); backup dos antigos em
`docs/backup_retratos_2026-11/`. O Daigo no jogo (foto do 3D) já era sem fundo.

Como conferir:
1. Folhas de contato: `docs/capturas_t393/folhas/contact_sheet_claro_1..4.png` (tabuleiro claro) e `contact_sheet_escuro_1..4.png`
   (tabuleiro escuro). Cada linha = um personagem; os 2 quadros da direita = a borda mais difícil ampliada 4x (cabelo, enfeites).
2. Telas do jogo: `docs/capturas_t393/` (`_1920_1080` = PC, `_1200_540` = celular): campanha (foto do chefe e fichas das fases),
   diálogo do chefe e do jogador, escolha do piloto, mecânico na garagem, reação do chefe no resultado (venceu/perdeu),
   editor de rivais e de fases. Para tirar de novo: `bash tools/capture_t393.sh`.
3. No jogo: menu > CAMPANHA (fichas com o rosto do chefe; CORRER abre o diálogo com o chefe "em pé" sobre a tela) e GARAGEM
   (o Oyassan na caixa de conversa). Atrás do retrato agora há uma luz de estúdio (laca ou azul-noite) em vez do cinza da foto.

Ficaram só razoáveis (diga se quer que eu refaça de outro jeito):
- **Corpo inteiro** (as imagens grandes, só em `docs/`, o jogo não usa): sobra um pouco de sombra no chão sob os pés
  (Ren: reflexo escuro; Renji: cinza entre as pernas; Mecânico: faixa escura embaixo).
- **Mecânico e Renji (busto), cantos de baixo**: o vão entre o braço e o corpo é fundo na sombra, com granulado parecido com
  tecido; parte saiu, parte ficou cinza-escuro. No jogo quase não aparece (o recorte 4:5 corta embaixo e as caixas escondem).
- **Cabelo preto sobre fundo escuro** (Ren, Daichi, Reika): os fios mais finos que tinham a mesma cor do fundo ficaram com um
  pouco do fundo escuro entre eles. Na interface escura não se vê; sobre um fundo claro aparece um contorno escuro.
Alternativa para esses casos: remoção de fundo pela Meshy (image-to-image) custa créditos (3 a 12 por imagem) e precisa da sua
autorização; não usei.

**Vozes (só estrutura, nada gerado):** ver `docs/VOZES_POR_PERSONAGEM.md`. Coloque as falas em
`docs/Personagens/<Nome - Apelido>/voz/<código>.mp3` (ex.: `voz/15.mp3`, `voz/boss_intro.mp3`; mecânico: `voz/enter_1.mp3`)
e rode `python -I tools/importar_vozes_personagem.py` (só mostra) e depois `... --aplicar` (converte e liga ao personagem;
a voz antiga fica como reserva).

A DECIDIR (vozes):
- (a) **O que você entrega**: um arquivo por fala (recomendado; 24 + 3 por chefe, 22 do mecânico) ou só uma amostra do timbre
  (aí as falas teriam de ser geradas no ElevenLabs a partir dela, com custo a aprovar).
- (b) **Para qual voz vão**: a voz de chefe já reservada `chefe_01`…`chefe_07` (recomendado) ou uma voz nova com o nome do
  personagem.
- (c) **Idioma**: chefes em japonês e mecânico em português (como hoje)?
- (d) Protagonistas continuam escolhendo uma das 17 vozes de jogador?

## T-398 — A CONFERIR e A DECIDIR (pinturas do Takeshi Mori + lona estampada, 2026-11-14)

**Sua pergunta: "dá para customizar a lona e parecer uma lona ainda?" Sim.** Nas cargas com lona, as pinturas que você
já usa no baú agora vão **na própria lona**, com cara de tecido: fosca, com rugas finas, barra dobrada com costura e
ilhoses embaixo, costura nas quinas e as cordas e os arcos passando **por cima** da imagem. À noite a imagem acende
de leve, igual aos murais.

- **Lona verde e graneleira**: Mural = os dois lados da lona; Pintura da traseira = atrás; Pintura do teto = em cima.
- **Caçamba tapada**: Pintura do teto = em cima da lona preta (precisa da "Lona da caçamba" instalada).
- Sem pintura, a lona continua a de fábrica. As Tampas (embaixo) continuam com a escolha delas.

**As suas 4 imagens do Takeshi** viraram 3 peças lendárias (o Mural é uma peça com um desenho em cada lado):
"Mori · Tigre branco e o vale dos templos (laterais)" (esquerdo = vale dos templos, direito = tigre no penhasco),
"Mori · Tigre branco na moldura de sakura (traseira)" e "Mori · Tigre branco entre as nuvens (teto)". Sem espelhar e
sem cortar. Elas ficam liberadas ao vencer o Takeshi **pela 2ª vez** (fase 7, a revanche), como as da Reika.

**Conferir (prints em `docs/capturas_t398/`):**

1. `folha_tarp_dia_noite.png` e `folha_graneleira_dia_noite.png`: em cima sem imagem, com as pinturas do Takeshi e à noite.
2. `folha_tarp_faces.png` e `folha_graneleira_faces.png`: lado direito, lado esquerdo, traseira, teto e de perto.
3. `tarp_de_perto.png` e `graneleira_de_perto.png`: veja as cordas por cima, a barra com ilhoses e as rugas.
4. `folha_cacamba.png`: caçamba tapada com o tigre no teto da lona (o caminhão do Takeshi é uma caçamba).
5. `folha_pinturas_antigas.png`: pinturas que já existiam (tigre branco, oni, dragão) na lona, outras cabines.
6. `folha_garagem.png`: a ficha avisa "Nesta carga a pintura vai na lona".

**Testar no jogo (PC):**

1. Opções > Avançado > ligue o **Modo de teste** (libera as peças de chefe).
2. Garagem > MODELO: escolha a **Lona verde** (ou a graneleira).
3. DECORAÇÃO > PEÇAS > LATERAIS > **Mural** > filtro WALLPAPERS > "Mori · Tigre branco e o vale dos templos" > COMPRAR E
   INSTALAR. Gire o caminhão: o tigre fica no lado direito, o vale dos templos no esquerdo.
4. TRASEIRA > **Pintura da traseira** > "Mori · ... (traseira)"; TETO > **Pintura do teto** > "Mori · ... (teto)".
5. Toque em NOITE para ver a imagem acesa de leve. REMOVER volta a lona de fábrica.

**Decidir:**

1. **Valores** das 3 do Takeshi (vêm de graça; contam para revenda e Destaque): mural ¥60.000 / +46, traseira ¥30.000 /
   +26, teto ¥24.000 / +20 (iguais às lendárias da Reika e do Daigo). Confirma?
2. **Teto**: o tigre da imagem desce para baixo; com o alto da imagem na frente do caminhão ele anda **para trás**
   (como a Reika: lua na frente). Prefere virar a imagem para o tigre andar para a frente?
3. **Lado direito**: o tigre olha para quem vê, o corpo apontando para a traseira (como desenhado). Ok assim?
4. **Formato da lona**: usei as fichas de pintura que já existem (Mural/Traseira/Teto vão na lona). A outra opção era
   uma escolha "Imagem da lona" na ficha, como as Tampas. Gostou assim?

O que pode dar errado: na primeira vez que um caminhão com lona estampada aparece, o jogo mede a lona (um instante,
uma vez por modelo). Para ver no celular é preciso um APK novo (+~2 MB de texturas).

## T-394 — conferir (vozes dos chefes e falas novas, 2026-11-14)

Cada um dos 7 chefes agora tem a SUA voz do ElevenLabs e 131 falas novas em japonês (a revisão do japonês por nativo ainda falta).

1. (a) Modo Criador > Banco de vozes: toque "Amostra da voz" de cada chefe. Deve tocar o mp3 do ElevenLabs. Se você tocar "Ouvir", aparece a legenda; se aparecer "sem áudio ainda", o mp3 ainda não foi colocado.
2. (b) Ficha do Daichi Shirogane > "Falas desta voz (18)" > ▶ em "Último chefe · final_2": deve aparecer a legenda da fala.
3. (c) Aba Fases > botão Voz na f07: deve aparecer uma fala de revanche do Takeshi Mori.
4. (d) Para gravar: siga `docs/AUDIO_VOZES.md`, seção "As 7 vozes dos chefes". Os mp3 vão em `docs/Personagens/<Nome - Apelido>/voz/<id>.mp3`. Depois rode `python -I tools/importar_vozes_personagem.py --aplicar`.

## T-394 — A DECIDIR (vozes dos chefes, 2026-11-14)

1) Liberar `game/data/rivals/boss_kanto/rival.tres` para trocar `voice` de `aniki_m40` para `chefe_01`? Hoje o Daigo corre com a voz antiga.
2) Pós-processamento de ±5% que separa os pares parecidos (Daigo × Ren, Takeshi × Daichi): manter, ou vozes puras (fx = 1,0 na tabela do gerador)?
3) Daichi falando como chefe yakuza (washi, -ja) sem dialeto de Hiroshima: ok?
4) Os protagonistas continuam com as 17 vozes de jogador?
5) Imagens do Daigo: quem tem a Meshy gera o lote pequeno de `docs/IMAGENS_DAIGO.md` (5 imagens, de 30 a 42 créditos; reserva de 150 intocável).

## T-391 — A DECIDIR (interior da cabine como peças, POR DENTRO na garagem, 2026-11-14)

O interior da cabine virou peças: banco, volante, quadro de instrumentos (digital ou híbrido), console e rádio PX.
Os mostradores de velocidade e marcha são os do jogo. Os prints ficam em `docs/capturas/novos/interior/`
(`bash tools/capture_t391.sh [PASTA] [casos]`).

**Decidir:**

1. **Rádio PX no teto**: a peça `int_cb_radio_t390` fica no teto. Na garagem POR DENTRO ela aparece, mas na corrida
   não, porque fica acima do campo de visão do motorista. Manter assim?
2. **Como o jogador obtém peças de interior**: hoje só os rivais do editor as mostram. Na corrida elas só aparecem com
   `--interior-parts=all`. Quer que apareçam para o jogador? Se sim, em qual lugar (loja, prêmio, Campanha) e qual
   preço? Isso mexe na economia, que está congelada: precisa da sua decisão antes.
3. **"Garagem em modo criador"**: entendi que é a garagem do editor de rivais (o modo criador). Está certo, ou você
   quis dizer outra tela?

**Testar no jogo (PC):**

1. Garagem: CÂMERA > POR DENTRO. Com `--interior-parts=all` as peças aparecem no interior.
2. Corrida: `godot --path game res://scenes/race/race3d.tscn -- --decorated --cockpit --interior-parts=all`, depois tecla F.
   O volante gira e o painel mostra velocidade e marcha.

**Pendência técnica (não é da T-391):** o teste `test_part_overlap_scene_t373::test_random_loadouts_touch_and_pairs_never_sunk`
falha com 7 casos de peças externas desde que as pinturas `*_mori_tigre` da T-398 entraram no sorteio da semente 373.
A correção depende de uma decisão: tirar as pinturas do sorteio ou ajustar o teste. Não foi mexido nisso.

## T-392 — A CONFERIR (props de oficina e escritório, garagem e menu, 2026-11-14)

Props da oficina e do escritório (estante, parede de ferramentas, relógio, ventilador, mapa). Capturas em
`docs/capturas/novos/props/pc` e `docs/capturas/novos/props/celular`.

**Como conferir:**

1. **Garagem:** afaste a câmera com a roda do mouse ou a pinça. A parede de ferramentas fica à direita do caminhão.
   O relógio mostra a hora do aparelho.
2. **Menu:** foco em CAMPANHA. O relógio e o mapa ficam no vidro atrás do Oyassan. Clicar no mapa abre a Campanha.

**Decidir: parede de ferramentas**

- **(a) Deixar como está (recomendado):** a parede só aparece afastando ou girando a câmera.
- **(b) Trazer para trás do caminhão na vista padrão:** aparece mais, mas fica entre a câmera e o caminhão ao girar.

**Observações:**

- O shader do mapa foi testado só com o renderizador de celular, no PC. Não foi testado num aparelho.
- As bordas rasgadas do mapa deixam pequenos rasgos claros nos cantos.

## T-399 — A CONFERIR e A DECIDIR (peças exclusivas do Daichi e do Renji, LOTE 1: aprovar o estilo, 2026-11-14)

19 peças novas, **só no editor de rivais**, cada uma **exclusiva** de um chefe (etiqueta "Exclusiva de ..."). Não aparecem na
loja, não se compram e não são prêmio (os itens extras dos chefes você adiou). **Não montei o caminhão deles**: é você que monta.
- **Daichi Shirogane** (yakuza): tema **dragão de ouro sobre laca preta** (neon vermelho). 10 peças.
- **Renji Kuroda** (homem de terno): tema **art déco noir / arranha-céu** (terno risca de giz = caneluras cromadas, leques
  de raios, lâmpadas de letreiro brancas). 9 peças. A **peça épica** é a **Coroa do arranha-céu** no deque frontal.
  As outras 2 ideias que pensei (e por que ficaram de fora) estão em `docs/DECISOES.md`, T-399.

**Imagens** (`docs/capturas_t399/`): `t399_daichi_pecas.png` e `t399_renji_pecas.png` (cada peça montada, dia e noite),
`t399_renji_x_daichi.png` (o caminhão inteiro de cada um, frente e trás, dia e noite), `t399_dragao_animacao.png` e
`t399_coroa_animacao.png` (a luz andando), `t399_blender_daichi.png` / `t399_blender_renji.png` (as peças sozinhas, Blender).

**Onde achar cada peça (PC):**
1. Ligue o **Modo Criador** → editor de rivais → escolha **Daichi Shirogane** ou **Renji Kuroda** → **EDITAR NA GARAGEM**.
2. Em **DECORAÇÃO**:

| Aba / encaixe | Daichi (dragão) | Renji (art déco) |
| --- | --- | --- |
| RODAS → Calotas | Calota do dragão enrolado | Calota de leque art déco |
| FRENTE → Para-choque frontal | Para-choque das garras de dragão | Para-choque de letreiro art déco |
| FRENTE → Grade frontal (só cabines chata, JAC, curta e Canter) | Grade da cara de dragão | Grade do arranha-céu |
| FRENTE → Viseira | Viseira de escamas de dragão | Viseira de letreiro art déco |
| TETO → Deque frontal | Deque do Oyabun | **Coroa do arranha-céu** (peça épica) |
| TETO → Segunda parte do teto | Baú de teto do dragão (vai POR CIMA do Deque do Oyabun) | (nenhuma: a coroa ocupa o teto) |
| LATERAL → Saias laterais | Saia de escamas de dragão | Saia de leques e risca de giz |
| LATERAL → Escapamentos altos | Chaminé do dragão subindo | Chaminé arranha-céu |
| LATERAL → Neon de chão | Neon de chão de escamas | Neon de chão risca de giz |
| TRASEIRA → Para-choque traseiro | Para-choque do dragão de ouro | Para-choque das torres de luz |

3. Ligue **NOITE**: o dragão do baú de teto acende a crista **em onda, do rabo à cabeça**; a coroa do Renji acende as janelas
   **de baixo para cima até a agulha**. As outras peças seguem o modo de luz escolhido na ficha, como as da loja.
4. Se você puser uma peça do Daichi no caminhão do Renji (ou o contrário), aparece o aviso "Exclusiva de ..." (não bloqueia).
5. Saia do editor: na garagem normal e na loja nenhuma das 19 aparece.

**Proposta de números (A DECIDIR; hoje o preço é 0 e só o destaque está gravado):**

| Encaixe | Peso (kg) | Destaque | Preço proposto |
| --- | --- | --- | --- |
| Calotas | 50 | 24 | ¥36.000 |
| Para-choque frontal | 500 | 42 | ¥76.000 |
| Para-choque traseiro | 330 | 42 | ¥76.000 |
| Grade | 65 | 18 | ¥26.000 |
| Viseira | 62 | 24 | ¥32.000 |
| Saias | 160 | 26 | ¥38.000 |
| Escapamentos | 95 | 22 | ¥34.000 |
| Neon de chão | 20 | 24 | ¥30.000 |
| Deque do Oyabun | 115 | 42 | ¥60.000 |
| Coroa do arranha-céu (épica) | 130 | 50 | ¥80.000 |
| Baú de teto do dragão | 95 | 24 | ¥30.000 |

**A DECIDIR:**
- (a) **Aprovar o estilo** de cada chefe (dragão para o Daichi; art déco/arranha-céu para o Renji) antes do lote 2.
- (b) **Raridade**: pus **lendária** (sua regra para itens de chefe). A T-382 usou "rara" (moldura neon na garagem). Fica lendária?
- (c) **Destaque gravado e preço 0**: o destaque conta no caminhão do chefe no editor; o preço só vale quando você decidir os prêmios.
- (d) **Grade**: fiz só a da família japonesa. Quer as versões HAYATE (painel largo) e americana (radiador) no lote 2?
- (e) **Renji sem "segunda parte do teto"**: a coroa ocupa o teto sozinha. Quer um baú art déco para usar com outros deques?
- (f) A cara de dragão da grade lembra uma máscara (chifres, bigodes, pérola na testa): está boa ou prefere outra cara?

## T-407 — A DECIDIR e A CONFERIR (6 rodas da Meshy, lote 1, 2026-11-14)

As 6 rodas são peças de roda **fora da loja**, só no editor de rivais (flag `wheels_t407`). Registro das gerações e
custos: `docs/MESHY_CRIADOS.md` (185 créditos; saldo 1.036; reserva 150 intacta).

**Como testar:** Modo Criador > garagem de um rival > categoria Rodas > câmera RODA > dia/noite.

**Prints (para ver antes do celular):**
- Folha com as 6: `docs/capturas/novos/rodas/rodas_todas.png`
- Uma por roda: `docs/capturas/novos/rodas/rodas_wheel_chrome_spokes.png`, `rodas_wheel_deep_dish.png`,
  `rodas_wheel_star.png`, `rodas_wheel_turbine.png`, `rodas_wheel_neon.png`, `rodas_wheel_rusty_work.png`

**A DECIDIR (3 decisões técnicas, proposta do Claude):**
1. **Triângulos e distância**: ~1.950 triângulos por roda cheia, usada só até 12 m; de 12 a 60 m entra o LOD1 (~300).
   Contra ~1.000 por roda das rodas atuais (estimativa, a conferir). Você aceita este custo?
2. **Peso no APK**: ~7,9 MB com a cor em 1024 (estimativa, não medida no APK), contra ~3,5 MB com a cor em 512.
   O número fica em `TEX` no `blender/scripts/build_t407_wheels.py`. Quer 512 (menos peso, textura um pouco menos nítida)?
3. **Peso, durabilidade e como o jogador obtém**: propostas por roda (kg / durabilidade): cromada de raios 45 / 60;
   prato fundo 55 / 65; estrela 45 / 60; turbina 50 / 55; neon 45 / 50; enferrujada de trabalho 60 / 80. Como referência,
   as calotas da loja são 40 / 60 e as jac_steel_rims 50 / 80. Hoje o jogador **não consegue** nenhuma (fora da loja, só no
   editor de rivais). Ficam assim, ou entram como prêmio de chefe ou na loja? Preço e Fama continuam sem valor.

**Riscos (o que pode não agradar):**
- A roda de raios (cromada) saiu com **8 raios largos**, e não os 16 raios finos pedidos.
- A roda de neon saiu com **9 raios** finos, e a luz só acende no **anel da aba** (os raios não acendem).
- A roda estrela tem **cantos escuros** na aba, visíveis só de muito perto.

---

## T-409 — A OUVIR e A DECIDIR (som do raio do duelo e TAM TAM TAM da chegada, 2026-11-14)

**Como ouvir:** pasta `docs/audio_t409/` (README lá): `antes_raio_largada.wav` / `depois_raio_largada.wav`, `antes_chegada_sequencia.wav` / `depois_chegada_sequencia.wav` e `depois_chegada_tam_tam_tam.wav`.

**Como testar no jogo:**
- Raio: corrida com `--intro=full` e o primeiro duelo da campanha; o raio cai perto de 7 s. Para a versão mais baixa, use `--reduce-flash`.
- Chegada: terminar qualquer corrida; cerca de 1,3 s depois da linha vem o TAM TAM TAM.

**Decisão pequena (confirmar):** a 1ª batida cai com a câmera de lado (1,27 s depois da linha). Se preferir o TAM na própria linha, troque `FinishSlam.start_s()` e o intervalo no script de síntese (`tools/synth_t409_sfx.py`).

**Riscos (o que pode não agradar):**
- No celular o grave de 50–60 Hz quase não sai.
- Online, o resultado do servidor pode chegar entre 1,27 e 2,57 s e encostar no jingle.
- A fala do rival pode coincidir com o TAM TAM TAM.

## T-404 / T-414 — A OUVIR e A DECIDIR (som novo dos motores, ElevenLabs afinado pelo giro, 2026-11-14)

**O padrão do jogo não mudou.** O som novo é uma opção para comparar.

**Como ouvir (5 minutos):** abra a pasta `docs/audio_t404/` (o README lá explica). Ouça `antes_6cil_padrao.wav` e logo
depois `novo_6cil_padrao.wav`; depois os outros 7 pares (escape reto, chaminés, cromado, cabine, preparado, V8, leve).
Cada arquivo tem 26 s: lenta, pé no fundo trocando marchas, solta, freia e para.

**Como testar no jogo:** Opções > Áudio > Som do motor > "Novo (ElevenLabs afinado)" e faça uma corrida. Para voltar,
escolha "Padrão". No editor do Godot: abra `game/scenes/tools/engine_audio_test.tscn`, aperte F6, na linha "Som"
clique em "Novo (ElevenLabs afinado)" e use ACELERAR / SOLTAR / DIRIGIR.

**O que as medidas dizem (ouça para confirmar):**
- Melhor que hoje: timbre mais parecido com gravação de verdade, mais brilho acelerando; emenda dos loops sem estalo.
- Pior que hoje: menos "tec-tec" das explosões e o tom acompanha menos o giro. O V8 acelerando é o mais fraco (soa mais
  como um rugido sem nota); o leve (Canter) acelerando é o mais forte.
- 3 dos 4 motores usam a mesma base ao soltar o acelerador (os clipes próprios saíram ruins e não foram usados).
- Na lenta o som novo tem mais grave (cerca de +5 dB em 31 a 125 Hz). Na T-298 você preferiu menos zumbido grave.

**Decisão (escolha uma):**
1. (Resolvido pelo Marco na T-418: o som novo virou o padrão.) Manter como estava: padrão "loops", som novo só como opção (+1,09 MB no APK).
2. Pôr o som novo como padrão nos motores de que gostar (diga quais: 6 cil., preparado, V8, leve).
3. Apagar o som novo (−1,09 MB no APK; os clipes ficam guardados em `audio_backup/t404_fontes/`).
4. Pedir a versão misturada: o som novo por cima do ritmo dos loops sintetizados (sem créditos; uma tarefa).
5. Gerar de novo só o V8 acelerando (cerca de 300 créditos), se o resto agradar.

**Custo:** 1.900 créditos de 30.000 (restam 28.100; a reserva de 15.000 para as vozes dos chefes está intacta).

## T-416 — A CONFERIR e A DECIDIR (peças da Meshy no jogo: grade e baú do Daichi, banco/lustre/câmbio, 2026-11-14)

**Qual é qual (Daichi):**
- NOVA "Grade da cabeça do dragão de ouro" = a cabeça dourada da Meshy. ANTIGA (alternativa) "Grade da cara de dragão".
- NOVO "Baú do santuário do dragão" = o pagode com o dragão e 2 lanternas. ANTIGO (alternativa) "Baú de teto do dragão".
- As duas versões aparecem lado a lado no editor de rivais; a ficha da nova diz "Alternativa à ...".

**Como testar (editor de rivais):**
1. Menu > Editor de rivais > Daichi Shirogane > Garagem.
2. DECORAÇÃO > FRENTE > Grade frontal: escolha "Grade da cabeça do dragão de ouro" e INSTALAR.
3. TETO > Segunda parte do teto: "Baú do santuário do dragão" (vai em cima do "Deque do Oyabun" se ele estiver instalado).
4. Botão NOITE (embaixo, à direita): os olhos e a boca do dragão acendem em vermelho e o neon de contorno acende; no baú,
   as lanternas e o neon acendem EM ONDA, da esquerda para a direita.

**Como testar (interior, LOJA):**
1. Garagem > DECORAÇÃO > INTERIOR: "Banco capitonê de veludo roxo", "Lustre de borlas aceso" e o encaixe novo "Câmbio"
   com "Câmbio de dragão de ouro". Compre e instale.
2. CÂMERA > POR DENTRO: banco roxo com frisos dourados e fita de LED rosa; arraste para cima para ver o lustre; para
   baixo, perto do volante, para ver o dragão na alavanca (olhos vermelhos).
3. NOITE: a lanterna do lustre deixa a cabine âmbar; os LEDs do banco e os olhos do dragão acendem.
4. Na corrida, tecla F (câmera de dentro): o lustre fica acima da vista (não tapa a estrada); olhe para a esquerda (Q)
   para ver o câmbio de dragão.

**Imagens:** `docs/capturas_t416/` (`t416_daichi_pecas.png` nova x antiga, dia e noite; `t416_daichi_caminhao.png`;
`t416_bau_onda.png`; `t416_editor.png`; `t416_interior.png`; `t416_blender_*.png` = as peças sozinhas).

**Números:** grade 9.270 triângulos de perto (3.934 de longe), baú 10.837 (4.047); a Meshy tinha 1,36 e 1,49 milhão.
Banco 5.231, lustre 4.074, câmbio 3.037 (limite do interior 6.000). Peso no APK das 5 peças: 2,9 MB.

**A decidir:**
1. Preço/Destaque do interior (proposta): banco 22.000/+14, lustre 20.000/+14, câmbio 14.000/+10; raridade incomum.
2. As antigas do Daichi (grade e baú da T-399) ficam como alternativa ou saem do jogo?
3. Montar a grade e o baú novos no caminhão do Daichi (hoje o rival ainda usa as peças da loja; o editor monta).
4. O neon da grade e do baú segue a cor L/R da peça: no caminhão do Daichi, se a cor dele usar neon âmbar, o contorno
   fica âmbar. Prefere o contorno SEMPRE vermelho?

## T-418 — A OUVIR e A DECIDIR (som do motor 'el' como padrão + V8 acelerando refeito, 2026-11-14)

**O padrão mudou.** O som novo (`el`) agora é o padrão no PC e no celular, a seu pedido. O antigo continua em
Opções > Áudio > Som do motor como "Loops sintetizados (antigo)".

**Como ouvir (3 minutos):** abra `docs/audio_t404/novo_v8_chamines_jake.wav` e compare com
`docs/audio_t404/antes_v8_chamines_jake.wav` (aceleração de 3 s a 15 s).

**Como testar no jogo:** Opções > Áudio > Som do motor = "Padrão" (agora o som novo); motor V8; pise fundo.
Compare com "Loops sintetizados (antigo)".

**A decidir:** o grave do V8 acelerando ficou bom ou embolou (+3,5 dB contra os loops)?

## T-419 — A CONFERIR e A DECIDIR (4 peças da Meshy do lote 2 no jogo: bull-bar, samurai, escamas e grade de neon, 2026-11-14)

**Qual é qual:**
- Bull-bar cromado com LED âmbar: peça da LOJA (para-choque frontal), em todas as cabines.
- Para-choque samurai e traseiro de escamas (Daichi) e grade de neon azul (Renji): EXCLUSIVAS, só no editor de rivais,
  fora da loja. As antigas do Daichi e do Renji continuam como alternativa.

**Como testar (loja):**
1. Garagem > DECORAÇÃO > FRENTE > Para-choque frontal: escolha o bull-bar com LED âmbar e INSTALAR.
2. Veja nas cabines (`docs/capturas_t419/t419_bullbar_cabines.png`) que ele cabe em todas.

**Como testar (editor de rivais):**
1. Menu > Editor de rivais > Daichi Shirogane (ou Renji Kuroda) > Garagem.
2. Cada peça exclusiva mostra "Exclusiva de ..." na ficha.
3. Instale o para-choque samurai e o traseiro de escamas (Daichi), ou a grade de neon azul (Renji).
4. Botão NOITE (embaixo, à direita): as lanternas do traseiro e o neon da grade acendem.

**Imagens:** `docs/capturas_t419/`: `t419_pecas.png` (as 4 peças), `t419_bullbar_cabines.png` (bull-bar nas cabines),
`t419_daichi_caminhao.png`, `t419_renji_caminhao.png`, `t419_editor.png`; as peças sozinhas em
`t419_blender_fb_bullbar_led.png`, `t419_blender_fb_samurai_daichi.png`, `t419_blender_rb_uroko_daichi.png` e
`t419_blender_grille_neon_renji.png`.

**Números:** LOD0 de 8.000 a 8.800 triângulos, LOD1 de 3.600 (limite 4.500). Peso no APK das 4 peças com miniaturas:
2,32 MB (limite do teste 2,5).

**A decidir:**
1. Preço do bull-bar (proposta): 32.000 ¥, Destaque 20, fama mínima 20, raridade incomum. Aceita ou muda?
2. Neon vermelho no samurai: o modelo não tem luz própria. Quer um neon vermelho do Daichi nele?
3. Montar as peças novas nos caminhões dos chefes, ou deixar só no editor de rivais?
4. Bull-bar com abas laterais (mais trabalho: versão BumperWrap), ou como está (sem abas)?

**Riscos:**
- O LED âmbar do bull-bar quase não se destaca do cromo à noite.
- O cromo cobre as escamas do traseiro (o relevo some de perto).
- O samurai não tem luz própria.

## T-429 — CONFERIDO pelo Marco em 2026-11-16 (degraus aprovados)

(Marco conferiu e aprovou os degraus. Texto original abaixo, sem mudanças.)

Garagem → Laterais → Degraus: instale qualquer um dos 5, troque a cabine e veja o degrau embaixo da porta, colado no caminhão.

Folhas em `docs/capturas/novos/pecas_t429/`: `t429_antes_depois.png` (principal), `_cabines`, `_lado` (noite com LED), `_cabine` (estribo deluxe), `_cargas`, `_pecas`.

Observação: na curta (carga base) e no Canter há só 20–22 cm entre roda e saia/escapamento, então o degrau fica estreito (cabe um pé); na americana fica por fora da caixa de degrau de fábrica. Quem tem o jogo antigo vê o modelo clássico nos caminhões dos outros (só visual, rede não muda).

## T-430 — CONFERIDO pelo Marco em 2026-11-16 (corpo do Renji fica cromado como está)

**O que mudou:** o corpo dos 2 foguetes da Meshy (Daichi e Renji) agora tem a seção do Foguete redondo (0,248 m), igual aos foguetes da oficina. Por isso o corpo fica deitado no teto. O Renji não flutua mais.

**Imagens:** `docs/capturas_t430/`: antes (`t430_antes_lado_a_lado.png`, `t430_antes_caminhoes.png`, `t430_antes_kits.png`) e depois (`t430_depois_lado_a_lado.png`, `t430_depois_caminhoes.png`, `t430_depois_kits.png`).

**Como testar (editor de rivais):**
1. Menu > Editor de rivais > Daichi ou Renji > Foguete.
2. Escolha "Foguete do dragão" (Daichi) ou "Foguete art déco" (Renji).
3. Ponha ao lado de um foguete redondo: a grossura é a mesma.

**Decidido pelo Marco (2026-11-16):** o corpo do Renji fica cromado como está (reflete o teto azul).

**Riscos:**
- O bico do Renji ficou mais longo (1,15 m; cauda 0,75 m). Cabe a partir de 3,1 m de teto; a menor caçamba é 4,5 m.
- As aletas laterais do Renji viraram tocos (a de cima continua visível).
- A miniatura da loja não foi refeita.

## T-425 — A CONFERIR e A DECIDIR (foguetes dos chefes com o tamanho da caçamba, 2026-11-15)

**O que mudou:** os foguetes da Meshy dos chefes (`rocket_ryu_missile_daichi` do Daichi e `rocket_deco_ship_renji` do Renji) agora cobrem a faixa inteira do teto da carga: cauda (aletas), meio (corpo esticado e repetido) e ponta (bico). Antes ficavam pequenos.

**Imagens:** `docs/capturas_t425/`: antes (`t425_antes_daichi.png`, `t425_antes_renji.png`, `t425_antes_kits.png`) e depois (`t425_depois_daichi.png`, `t425_depois_renji.png`, `t425_depois_kits.png`, `t425_depois_perto.png`, `t425_depois_barras.png`).

**Como testar (editor de rivais):**
1. Menu > Editor de rivais > Daichi ou Renji > Foguete.
2. Escolha "Foguete do dragão" (Daichi) ou "Foguete art déco" (Renji).
3. Troque a cabine e a carga e veja que o foguete vai do início ao fim do teto.

**Decisão para o Marco (opcional):**
- Meio esticado 2x (atual) ou 3x (menos triângulos, escamas mais alongadas).

**Riscos:**
- De perto, o corpo do Daichi fica facetado e avermelhado (é a cor da textura).

## T-424 — A CONFERIR (torii e leque aceitam o baú, 2026-11-15)

**O que mudou:** o torii do Daichi e o leque do Renji agora aceitam o baú. O baú fica no teto e o topo vai em cima, encolhido (0,45 a 0,75 do tamanho) até caber na altura máxima do teto. Nos baús do dragão e do santuário (sem tampa plana), o estrado ganha 4 pés (dourados no torii, cromados no leque). Sozinho, o topo continua com 1,24 m.

**Imagens:** `docs/capturas_t424/`: `t424_daichi.png`, `t424_renji.png` (os caminhões), `t424_cabines.png` (cabines), `t424_kits.png` (kits).

**Como testar (editor de rivais):**
1. Menu > Editor de rivais > Daichi Shirogane > Decoração > Teto.
2. Instale o Deque do portal torii do dragão e depois o baú do santuário ou qualquer outro baú.
3. Não deve aparecer "não cabe", e o torii fica em cima do baú.
4. Faça o mesmo com o Renji e o leque (Renji Kuroda > Decoração > Teto).

**Opções para o Marco:**
- A Coroa do Renji também aceitar baú? É uma linha no catálogo e um teste. Hoje não aceita.
- Tamanho do topo em cima do baú: o limite é a constante `K_MAX` em `crest_stack.gd`.

## T-421 — CONFERIDO e DECIDIDO pelo Marco em 2026-11-16 (12 peças exclusivas dos chefes Daichi e Renji, da Meshy, 2026-11-15)

Decisão de 2026-11-16: as viseiras óculos baixas e rasas e os topos do Deque frontal (que tiram o baú do Daichi, com o torii) ficam como estão por enquanto. O Marco reavalia depois.

**Qual é qual:**
- Daichi (5): topo torii (`deck_torii_daichi`), viseira das escamas de ouro (`visor_ryu_uroko_daichi`), viseira óculos
  (`visor_ryu_megane_daichi`), barra de foguete do dragão (`rocket_ryu_daichi`), foguete do dragão (`rocket_ryu_missile_daichi`).
- Renji (7): Deque do leque de arranha-céus (`deck_fan_renji`), viseira da linha de arranha-céus (`visor_deco_sky_renji`),
  viseira óculos art déco (`visor_deco_specs_renji`), barra de foguete art déco (`rocket_deco_renji`), foguete art déco (`rocket_deco_ship_renji`),
  para-choque das aletas de arranha-céu (`fb_deco_sky_renji`), para-choque traseiro das colunas de luz ciano (`rb_deco_sky_renji`).
- Todas são EXCLUSIVAS, sem preço. Cada uma tem uma alternativa já existente (a peça antiga continua no jogo).

**Como o encaixe funciona agora:**
- Topos (torii e leque) entram no Deque frontal (andon, 1,24 m), como alternativa de `deck_oyabun_daichi` e `deck_crown_renji`.
  Com o torii, o Daichi fica SEM baú em cima.
- Foguete: a barra esticável é a peça principal. O foguete de verdade é a alternativa e fica só na ponta da frente da faixa.
- Viseira óculos: 0,18 m de altura, hastes achatadas. Tem uma régua preta nas costas para encostar na testa.
- Traseiro do Renji: a lanterna traseira (`lamp_tail`) fica embaixo das colunas ciano.

**Como testar (editor de rivais):**
1. Menu > Editor de rivais > Daichi Shirogane (ou Renji Kuroda) > Decoração > Teto. Veja Deque frontal (torii ou leque),
   Viseira, Foguete.
2. Depois, Frente e Traseira.
3. Cada peça mostra "Exclusiva de ..." na ficha.
4. Botão NOITE (embaixo, à direita): o neon das peças acende (vermelho do Daichi, ciano do Renji).

**Imagens:** `docs/capturas_t421/`: `t421_pecas_daichi.png`, `t421_pecas_renji.png` (as peças), `t421_daichi_caminhao.png`,
`t421_renji_caminhao.png` (caminhões), `t421_cabines.png` (cabines), `t421_editor.png` (editor de rivais). As peças sozinhas
no Blender estão em `docs/capturas_t421/t421_blender_*.png`.

**Números:** 12 peças com LOD1. Peso no APK: 3,9 MB nas 12 (3,2 MB nas 8 originais). Teste: `-- --only=meshy_parts_t421`.

**Decisões (resolvidas):**
1. Baú com o torii: RESOLVIDA. O Marco disse "aceita baú sim" (T-424): o torii e o leque aceitam o baú.
2. Viseiras óculos (Daichi e Renji): RESOLVIDA. Mantidas (decisão do Marco).

## Pós-T-405 a T-421 — A CONFERIR/DECIDIR (2026-11-15)

Resumo do que mudou: garagem de cima sem tela preta (T-405), HUD/pausa/resultados com a identidade do menu (T-410), sons novos de largada, chegada, assinatura e trovão (T-414/T-421), 29 modelos da Meshy dos lotes 2 a 4 prontos mas ainda fora das fases (T-420). Detalhes em `docs/STATUS.md`, seção "Pós-T-405 a T-421".

### A CONFERIR

**(a) PC, corrida de dia e de noite**
- Placa de posição com o número aceso.
- Relógios LED e velocímetro com anel dourado.
- Largada com 3 luzes e número dourado.
- Plaqueta laqueada ao largar e ao ultrapassar.

**(b) Celular, ou PC com `--touch`**
- Botões do mesmo tamanho, com os ícones novos.

**(c) Pausa e resultado**
- Pausa (tecla ESC): fita e ondas.
- Resultado: régua dourada.

**(d) Garagem**
- Vista de cima (câmera do teto) sem tela preta (T-405).

**(e) Sons (T-414 / T-421)**
- Pasta `docs/audio_t414/trovao/`: ouvir o 00 (antigo) e o 1, 2 e 3 (novos).
- No duelo: o trovão ao cair o raio (o raio em si não faz som).
- Chegada B: ao cruzar a linha.
- Assinatura (T-444): fechar e abrir o jogo; no menu inicial toca a assinatura (~14 s) e depois a música do menu. Era isso que você queria, ou ela deveria tocar em outro momento (ex.: abertura do duelo)?
- No celular: conferir a largada no VAI, sem chiado; testar mudo e volume.

**(f) Capturas do HUD**
- `docs/capturas/novos/hud/folha_antes_depois.png`.

**(g) Capturas da Meshy (T-420)**
- `docs/capturas/novos/meshy_t420/lote2_final.png`, `lote3_final.png` e `lote4_final.png`.

### A DECIDIR

**1. Turbo e airbag como peça (T-423)**
- (a) Encaixe novo visível: turbo exposto no capô, airbags à mostra.
- (b) Só enfeite da oficina.
- (c) Melhoria de desempenho sem visual (mexe na economia, que está congelada).

**2. Créditos da Meshy**
- Saldo 161, reserva 150. Renovação em 2026-12-10.
- Outra sessão também gasta na mesma conta.

**3. APK**
- Os 38 MB de `game/assets/props/meshy_t420/` entram no APK mesmo sem uso.
- Excluir da exportação até serem colocados nas fases? (recomendado)

**4. Aceitar ou refazer**
- Máquina de bebidas com pseudo-letras.
- Poste de luz sem braço.
- Placa redonda grande.
- Para-barro largo.

**5. Degraus e calotas**
- Degraus: 5 peças clássicas sem substituta. Recomendado refazer na T-408.
- Calotas: manter.

**6. Tetos raros**
- Quem usa cada teto raro, e como obter interior, rodas e tetos. O Marco define ao editar.

**7. Telas citadas**
- Duas telas citadas ficam como estão.

## T-423 — A CONFERIR e A DECIDIR (4 peças externas da Meshy na loja, 2026-11-15)

Feito: aro, chaminé, grade e para-choque da T-390 viraram peças da LOJA, raridade incomum, fama mínima 20.
Turbo e bolsa de ar NÃO entraram (esperam decisão).

**Conferir:** GARAGEM → LOJA. As 4 peças aparecem como incomuns a partir de Fama 20 (Rodas/calotas, Escapamentos,
Grade, Para-choque frontal). Capturas: `docs/capturas/novos/pecas_t423/t423_antes_depois.png`, `t423_noite.png`,
`t423_cabines.png`.

**Decidir:**
1. Preços e Destaque propostos (tabela da DECISOES, T-423; também em `docs/BALANCEAMENTO.md`, T-423).
2. Aro com cerca de 2.900 triângulos por roda (com cerca de 2.000 o disco quebra). Manter?
3. Proteção da chaminé como textura clara em vez de cromo. Aceitar?
4. Grade só nas cabines japonesas, ou testar nas chatas largas e na americana?
5. Turbo e bolsa de ar: sem encaixe. Sugestão: virar enfeite da oficina.

## T-408 — A CONFERIR e A DECIDIR (remodelagem das peças, 2026-11-15)

Feito (commit 0f693297): normais e z-fighting refeitos em 52 modelos (fatias 1 e 2); buzina apoia na viseira (fatia 4).
Fatias 3 e 5 esperam você. Fatia 6 não iniciada.

**Conferir na garagem:**
- Canter com VISEIRA "em V larga" + BUZINA "de navio" (buzina por cima da viseira, sem atravessar).
- Para-choques traseiros e da frente sem piscar na caixa da placa.
- Escadas sem piscar no estribo.
- Caçamba com lona sem rolo escuro do lado errado.

Folhas em `docs/capturas/novos/pecas_t408/`: f1_normais_antes_depois.png, f2_zfighting_antes_depois.png,
f4_buzina_viseira_antes_depois.png, f3_estado_tanque_cacamba.png.

**Decidir:**
- 3a. Escapamentos altos na caçamba com cabine chata, americana ou HAYATE: o protetor da caçamba ocupa o vão
  (só ~3 cm livres; o escapamento entra 9 a 14 cm). Opções:
  (a) escapamento alto não cabe nessa combinação;
  (b) encurtar o protetor no modelo da caçamba (regera os encaixes `dump_*` e `part_nudge`);
  (c) aceitar como está (KNOWN_COMBO).
  → decidido (T-428): 3a = b + c; 3b = c.
- 3b. Para-choque traseiro no tanque cruza 2 mm no cromo. Aceitar? (recomendado: sim)
  → decidido (T-428): 3a = b + c; 3b = c.
- 5. Degraus: tarefa própria (medida nova nos 56 caminhões e modelos) OU retirar da loja como os outros clássicos
  (mexe em reembolso e economia). Ver também a seção "T-389".

Motivo: pedido do Marco (2026-11-14). Detalhes em `docs/STATUS.md` (seção "T-408") e `docs/AUDITORIA_PECAS.md` (seção 15).

### T-428 — conferir

Garagem → caçamba → cabine chata/americana/HAYATE → LATERAL > Escapamento: sem peça aparece o tubo perfurado escuro atrás da cabine; com o escapamento em J ou o duplo de neon o tubo some e a peça aparece inteira; tirando a peça o tubo volta.

Folhas: `docs/capturas/novos/pecas_t428/t428_antes_depois.png` (principal), `t428_depois.png`, `t428_depois_lona.png`.

Se preferir que o protetor nunca suma, dá para afinar o modelo (perde o visual grosso).

## T-427: objetos da Meshy nas fases — APROVADO pelo Marco em 2026-11-16 (3 pontos opcionais aceitos)

Abrir `docs/capturas/novos/fases_t427/antes/` e `depois/` (mesmos nomes, dia e noite) e as folhas `folha_placas_dia.jpg` e `folha_placas_noite.jpg`. Ou rodar a corrida nas 3 rotas: porto e parada no começo do litoral, dunas do lado do mar, santuários na serra. Comparar com `-- --no-meshy-props` (desliga os objetos).

Perguntas:
1. Cidade só com as placas na mureta e as cabines do pedágio, ok?
2. Tirar algumas árvores para abrir clareira, ok?
3. Textos 工事中, 渋滞注意, 合流注意, 霧 注意, この先 渋滞 / 2km, ok?

Medidas: +0 a +8 chamadas de desenho; corrida no alto 769 vs 762 chamadas, 125 vs 122 FPS; montagem 70–130 ms no PC (celular falta medir).

## T-432 (economia)

Perguntas da seção 8 de `docs/ECONOMIA.md`, copiadas como estão:

1. **Alvo**: o casual (30 min/dia) terminar o caminhão em ~2 meses (~30 h de jogo) está bom? Ou prefere ~1 mês ou ~3 meses?
2. **"Intenso não passar de metade"**: entendi "o intenso leva pelo menos ~metade dos dias do casual" (ficou 0,45). É isso?
3. **Combustível**: aprova tanque de 6 corridas e 1 por hora? Que nome no jogo (combustível, diesel, turno do motorista)?
4. **Derrota pagar 25% do frete** (hoje paga 0; muda o GDD)?
5. **Dano lateral**: as saias/paralamas quebram em quase todo duelo. Abrir uma tarefa para rever o dano entre caminhões, ou
   deixar e contar só com a oficina grátis?
6. **Lendárias a ~13–18 vitórias (572–792 mil ¥)** e raras a ~5–9: muito caro? Quer também uma trava de Fama nelas?
7. **Destaque mínimo por fase da Campanha** (campo novo) para a Campanha durar ~1 mês para o casual?
8. **Corrida rápida** passar de 25.000 ¥ para 1.500 ¥ (e não gastar combustível)?
9. **Bônus do dia** (4 primeiras vitórias ×1,75) e **rendimento decrescente** (−25% por repetição no dia): aprova os dois?
10. **Perfis de hoje** (o seu e o dos amigos): manter saldo e peças como estão, ou zerar o saldo na troca de economia?
11. **Fama** virar "experiência" (6–12 por vitória + 10% do Destaque, em vez do Destaque inteiro): ok?
12. **Anúncio/gemas** (no futuro): só para pular espera e encher o tanque, nunca para vender peça. Confirma?

Arquivos para olhar (pasta `docs/economia/saida/`):

- `docs/economia/saida/economia.xlsx`
- `docs/economia/saida/grafico_caminhao_completo.png` e `docs/economia/saida/grafico_pecas.png` (na mesma pasta)

## T-434 (economia nova, atrás de interruptores)

Tudo está DESLIGADO por padrão: o jogo continua como antes até você ligar. Só offline.

Passo a passo:

1. **Ligar**: Opções > Avançado > "Economia nova (teste)". Ligue uma chave ou todas.
2. **Combustível**: o menu mostra COMBUSTÍVEL 6/6. Com 6 fretes, no 7º aparece TANQUE VAZIO. A corrida rápida continua grátis. Depois de 1 hora, o tanque volta 1 (1 por hora).
3. **Reparo com tempo**: depois de bater, vá em Garagem > REPARO. Aparece OFICINA GRÁTIS (com cronômetro; o mecânico comenta) ou PAGAR AGORA.
4. **Preços e pagamentos novos**: a loja fica mais cara. O recibo mostra as linhas novas. O saldo sobe exatamente o total do recibo.
5. **Nível do caminhão**: a placa na garagem tem uma barra.
6. **Botões de anúncio e gemas**: aparecem "(EM BREVE)" e não fazem nada.

Se algo estranho aparecer: desligue a chave e me mande o texto do Output do Godot.

**Pergunta 1 — dano lateral entre caminhões.** Hoje as saias e paralamas quebram peça em quase todo duelo (medição da T-432). Isso tira do jogador o "bater menos = ganhar mais". Escolha:
- (a) diminuir só o dano do encosto lateral, para quebrar só em batida forte; ou
- (b) deixar como está e contar com a oficina grátis.

Sugestão para qualquer uma das opções: mostrar no resultado "as batidas custaram: ¥X de carga + N peças na oficina (~Y h)".

**Pergunta 2 — três interpretações a confirmar.** Eu escolhi estas regras; diga sim ou outra regra:
1. **Bônus do dia**: como no simulador, vale até a 4ª vitória do dia, inclusive derrotas que pagam 25%.
2. **Prazo estourado paga 0** (`timeout_pay` em `game/data/economy/params.tres`).
3. **Fama nova e Destaque mínimo de fase**, dentro de `curva_preco`.

## T-436 (encosto lateral entre caminhões, sua opção a)

O que mudou: o encosto de lado entre caminhões agora causa 8% do dano nas peças. A peça só quebra numa batida forte de
verdade, ou se você insistir em bater várias vezes. Batidas de frente, de traseira e no trânsito continuam iguais.
Vale para todos, inclusive online (protocolo de rede 34: para jogar online, gere um APK novo quando quiser).

Como testar (PC ou celular):

1. **Encostar de leve não quebra:** num duelo, deixe o rival fechar você de lado, ou troque de faixa encostando nele
   com a mesma velocidade. No fim da corrida, as saias e os paralamas devem aparecer inteiros ou só amassados.
2. **Bater forte quebra:** chegue bem mais rápido que o rival (uns 25 km/h a mais) e troque de faixa em cima dele.
   A peça do lado deve quebrar.
3. **Insistir quebra:** encoste de lado 5 ou 6 vezes seguidas. A saia acaba quebrando.
4. **Linha nova no resultado** (só com a economia nova ligada: Opções > Avançado > "Economia nova (teste)", chave
   "reparo com tempo"): no quadro DANOS aparece "As batidas custaram: 2.880 ¥ de carga + 2 peças na oficina
   (~1 h 35 min)". O ¥ é o mesmo valor da linha "Perda de carga" do recibo. Sem batidas, aparece "Direção limpa: as
   batidas não custaram nada". Para ver sem correr: `-- --demo=result_crash` ou `-- --demo=result_clean`.

Números (30 duelos por linha, mesmas sementes): duelos com peça lateral quebrada caíram de **100%** para **40 a 53%**,
e as peças quebradas por corrida caíram de **3,3** para **1,3 a 1,9**. O que ainda quebra vem das fechadas fortes do
rival e das batidas no trânsito. Tabela completa em `docs/BALANCEAMENTO.md`, seção T-436.

**Pergunta 1: o casual ficou um pouco rico demais.** Bater de lado também estragava a carga, e agora estraga menos.
Com isso, o casual completa o caminhão em **51 dias** em vez de 58 (12% mais rápido; o limite combinado era 10%).
- (a) Baixar o frete da economia nova de ×0,30 para **×0,27**: volta a ~56 dias. É só um número em
  `game/data/economy/params.tres`. Eu NÃO apliquei.
- (b) Deixar assim: ~7 semanas em vez de ~8.

**Pergunta 2: os números do encosto estão bons?** Encosto = até 7 m/s, batida forte = a partir de 11 m/s, encosto
com 8% do dano. Se no jogo as peças ainda quebrarem fácil demais (ou nunca), me diga, que eu ajusto.

## T-439 (conta e loja)

Plano completo (proposta, nada no jogo ainda): `docs/CONTA_LOJA.md`.
As 17 perguntas abaixo são a seção (j) desse arquivo, copiadas sem mudança.

1. **Cabine paga = americana** (e o baú pequeno grátis, como primeiro caminhão)? Concorda com a justificativa da seção (f)?
2. **Preços:** americana a R$ 9,99, pacote de pinturas a R$ 4,99, buzinas a R$ 2,99? Ou prefere outros valores?
3. **Caminhão inicial:**
   - (a) baú pequeno fixo, com médio, longo, graneleira e Canter comprados com ¥ e Fama (recomendado: muda a economia, hoje eles são grátis);
   - (b) escolher entre os 4 grátis de hoje;
   - (c) escolher entre baú pequeno e Canter.

   E "baú pequeno" é o `leve` (baú curto de 6 t), certo?
4. Na tela de escolher cabine, **mostrar a americana com cadeado** ou só mostrar na garagem depois do tutorial?
5. Deixar o jogador **testar a americana numa corrida rápida** antes de comprar (sem ¥, sem Fama)?
6. **Nome:** pode repetir (com `#4821`), troca grátis uma vez e depois uma vez a cada 30 dias? Algum nome proibido além dos palavrões?
7. **Login:** aprova convidado + Google no Android + "vincular com o celular" no PC, **sem senha própria**?
8. **Perfis de teste de hoje** (seu e dos amigos): viram contas `tester` (tudo pago liberado)? Quem não for testador e usava a americana ganha ela de presente (`legacy`)?
9. **Servidor:** começar com tudo dentro do servidor Godot com SQLite (opção A, mesma stack) e só passar para Python + PostgreSQL (opção B) quando vier a assinatura VIP? Ou já começar na B?
10. ~~**Nome do pacote** no Google Play: manter o antigo ou trocar?~~ **Respondida em 2026-11-17 (T-457): `com.gdm.chromedynasty`** (estúdio GameDev.M / GDM).
11. **Conta de desenvolvedor:** pessoa física ou MEI/CNPJ? (Afeta impostos e, possivelmente, o endereço exibido na loja.) Já tem a conta do Play Console?
12. **Público-alvo** na Play: 13+? 16+? 18+? (Pesa nas regras de criança, anúncios e ECA Digital.)
13. **PC:** confirma "não vender no PC por enquanto; o PC usa o que foi comprado no celular"?
14. **Cabines novas da Meshy para vender:** concorda em esperar as vendas da americana antes de investir nisso? Em que plano da Meshy os modelos foram gerados (por causa da licença comercial)?
15. **Licença dos modelos de terceiros** (T-115, inclusive o Kenworth da americana e o CF500 da cara chata): de onde vieram e qual licença? Sem isso, nem a venda nem a publicação são seguras.
16. **Atalhos com gemas:** teto por dia (encher o tanque 2 vezes, recuperar pagamento 1 vez) está bom?
17. **Ordem:** começar pela E1 (teste técnico no seu celular) assim que você criar o app no Play Console? Ou quer primeiro as telas de cadastro (E3), que não dependem do Google?

## T-460 · diagnóstico do celular (2026-11-18) — A CONFERIR

**O que mudou:** nada no jogo foi corrigido. Fizemos só o diagnóstico (`docs/DIAG_CELULAR_2026-11.md`) e um APK de
teste (`builds/chrome-dynasty-teste-2026-11-18-t460.apk`) que escreve um log extra das vozes no logcat. Esse log é
temporário: a T-461 tira.

**Como testar no celular** (7 passos, com o cabo ligado no PC; mais detalhes em `docs/MEDICAO_CELULAR.md`):

1. Instale `builds/chrome-dynasty-teste-2026-11-18-t460.apk` por cima do jogo atual (o save continua).
2. No PC: `D:\DEV\android-tools\sdk\platform-tools\adb.exe logcat -c` e depois
   `D:\DEV\android-tools\sdk\platform-tools\adb.exe logcat -s godot > builds\logcat_t460.txt` (deixe rodando).
3. Cronometre (relógio do celular ou do PC): abrir o jogo até o menu; menu → garagem; menu → Campanha → CORRER → fim
   do diálogo → abertura do duelo começar. Mande os 4 tempos.
4. OPÇÕES > Avançado > Medidor de desempenho: ligue; jogue a fase f01 até o fim. Mande o relatório copiado (cole no WhatsApp).
5. Durante a fase, toque no botão VOZ 3 vezes e veja se a legenda do rival aparece. Mande "legenda aparece? sim/não".
6. Pare o logcat (Ctrl+C) e mande o arquivo `builds\logcat_t460.txt`.
7. OPÇÕES > Áudio: anote Volume das vozes, Música, Efeitos e se "Falas fortes" está ligada. OPÇÕES > Controles: diga se
   a Vibração do celular está ligada.

**Perguntas:**

1. **A legenda do rival aparece na corrida?** (nome + frase embaixo do rival). Sim = o jogo decide falar e o problema
   é só o som. Não = o rival não está falando (distância, gatilhos ou dados).
2. **Quais os valores de Volume das vozes, Música, Efeitos, Falas fortes e Vibração?** (anote o que aparece na tela de
   OPÇÕES > Áudio e OPÇÕES > Controles).

## T-473 · tela de carregamento (2026-11-18) — A CONFERIR

**O que mudou:** existe uma tela de carregamento nova, com caminhão neon, rival da fase à direita, barra de progresso
em porcentagem real e dicas do jogo que trocam a cada 4 segundos. Ela aparece antes do menu principal, na Campanha
(antes da corrida, enquanto ela monta) e na Garagem e em "sair da corrida". A tela só aparece se a espera passar de
0,3 s. Com a opção "Reduzir efeitos", a tela fica sem animação.

**Como testar no PC** (com o Godot):

1. Abra o jogo: a tela de carregamento aparece antes do menu.
2. Vá em CAMPANHA > CORRER e passe o diálogo: a tela aparece com o rival da fase enquanto a corrida monta.
3. Garagem e "sair da corrida" também passam por ela.

**Ver a tela sem jogar** (Git Bash, na raiz do projeto):

```
/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe --path game res://scenes/ui/TelaCarregamento.tscn -- --loading-demo=anim --loading-stage=f05
```

Acrescente `--lang=en` para ver em inglês, ou `--reduce-ui-fx` para o modo sem efeitos.

Prints prontos em `docs/capturas_t473/`: `contact_sheet.png` (folha com os modos), `real_campanha_corrida.png` (tela real
no meio da montagem da corrida) e `real_abertura_menu.png` (abertura do jogo).

Observação: ainda não foi testado no celular. Para ver no celular é preciso um APK novo.

**(a)** As 30 dicas estão boas? Quer trocar ou acrescentar alguma? (textos em `game/data/i18n/pt-BR.json`, chaves `loading.tip.01` a `loading.tip.30`)

**(b)** A tela parada em 74% durante a montagem do menu na primeira abertura incomoda? (Resolver isso é a T-462.)

## T-441 (Supabase) — RESPONDIDA pelo Marco em 2026-11-17

Esquema da conta, save, loja e gemas em SQL, APLICADO no banco em 2026-11-17 (T-453, conferido): `docs/conta/` (leia `docs/conta/README.md`). Nada muda no jogo ainda. As três perguntas foram respondidas (decisões em `docs/DECISOES.md`, linha de 2026-11-17). Pendente: colar e rodar o SQL no painel do Supabase.

1. **Opção B com Supabase no lugar do SQLite?** **Respondida: APROVADO.** A conta e a loja ficam no Supabase (login Google, banco PostgreSQL com regras de acesso por linha); o servidor Godot continua fazendo a corrida e valida o login.
2. **Prazo de exclusão de conta de 7 dias?** **Respondida: APROVADO** (o recomendado).
3. **Trocar "vincular com o celular" no PC por "entrar com Google pelo navegador"?** **Respondida: APROVADO.** No PC, entrar com Google pelo navegador. No celular (Android), entrar com Google Play (Play Games) ou com a conta Google.


## T-445 — A DECIDIR e A CONFERIR (carregamentos, 2026-11-17)

A Campanha (tela do rival) abre em 0,6 s no PC e a corrida ganhou linha dourada de progresso no carregamento. Três perguntas:

**(a)** Preparar tudo atrás da tela preta para a abertura do duelo ficar lisa no 1º segundo (~1 s a mais de preto)?

**(b)** Ler a garagem em segundo plano no menu (abre ~2 s mais rápido, usa mais memória no celular)?

**(c)** Conferir no celular: a tela do rival da Campanha abre em ~1 s? A linha dourada sobe na tela de carregamento da corrida?

## T-446 — A DECIDIR (pórtico de chegada, 2026-11-17)

O pórtico de chegada ganhou torres de treliça cromada, andons ゴール, faixa xadrez, lâmpadas em sequência e, à noite, luz no chão. Folha principal das capturas: `docs/capturas/novos/chegada_t446/folha_t446_principal.jpg`. Três perguntas opcionais:

**(a)** A palavra CHEGADA ficou um pouco menor de longe (ganhou o brasão e os xadrezes do lado). Aumentar?

**(b)** As lâmpadas em sequência andam sempre. Com "Reduzir efeitos" ligado, devem ficar paradas?

**(c)** As cores (andon vermelho, neon rosa e ciano) podem mudar por rota ou por chefe?

## T-450 — A DECIDIR (Segunda parte do teto, 2026-11-17)

Nos deques sem face plana (Deque com sobrancelhas neon e Capa de teto com 3 luzes), o baú e os cilindros agora podem ir POR CIMA, em 4 pés cromados. A ficha mostra a posição real. Quando a posição não cabe, a opção fica apagada e o aviso explica o motivo. Ganhou 7 peças novas de teto.

**Como testar** (no PC, com o Godot):

1. Garagem > DECORAÇÃO > TETO > Segunda parte do teto.
2. Escolha o Deque com sobrancelhas neon e um Baú com LED.
3. Toque POR CIMA: o baú sobe em pés cromados. Toque POR BAIXO: o baú fica embaixo do deque.
4. Role a lista para ver as 7 peças novas.
5. "Ver no caminhão" não gasta nada.

Capturas em `docs/capturas_t450/`. Preços e Destaques das 7 peças: `docs/BALANCEAMENTO.md`, seção "Segunda parte do teto, leva 2 (T-450)".

**(1)** Os preços e os Destaques das 7 peças novas estão bons?

**(2)** Na Capa de teto com 3 luzes, o baú em pés por cima ficou bom ou prefere só por baixo?

## T-454 · conta no servidor (2026-11-17)

**O que mudou:** o servidor dedicado ganhou o modo conta (login pelo Supabase). Ele vem **desligado por padrão**. Com o modo desligado, nada muda no jogo: o servidor funciona como antes, com código de jogador e perfis em JSON. Para ligar o modo conta, use `--account=on` depois de `--`. O protocolo continua 35. Ainda não existe tela de login no jogo (isso é a parte 2).

Para ligar no PC (Git Bash, na raiz do projeto): `godot --headless --path game -- --server --account=on`

**Passos no painel do Supabase** (fazer uma vez só):

1. Authentication → Sign In / Providers → **Anonymous sign-ins: ligar** (é o login do convidado).
2. Authentication → **Manual linking: ligar** (o convidado depois vira conta Google).
3. Project Settings → API Keys → **criar uma Secret key** para o servidor. Guarde a chave fora do projeto: nunca no Git, nunca no APK, nunca em arquivo do projeto.

**Comando da sonda** (só leitura: não cria usuário e não grava nada). Rode no Git Bash, na raiz do projeto. Ponha as duas variáveis só no terminal, sem salvar em arquivo:

```
export SUPABASE_URL=https://<ref do projeto>.supabase.co
export SUPABASE_SECRET_KEY='<cole a chave secreta aqui>'
godot --headless --path game -s res://tools_dev/account_probe_t454.gd
```

Deve aparecer `JWKS: HTTP 200, 1 chave(s) usavel(is) ES256` e `srv_get_account(UUID inexistente): HTTP 200 -> no_profile`.

## T-456 · tela de entrada e cadastro (2026-11-17) — A CONFERIR

**O que mudou:** na primeira vez que o jogo abre, aparece "Entrar com Google" ou "Jogar como convidado". Depois vem o
cadastro em 6 passos: nome (com o botão Sortear), personagem, cabine (a Americana aparece com cadeado e só diz
"Disponível na loja depois do tutorial"), primeiro caminhão (baú pequeno ou baú médio, os dois grátis), cores e o resumo.
"Para a estrada" abre a Campanha (a primeira corrida). **Nada disso é obrigatório para jogar:** sem internet ou sem a
configuração do Supabase, "Jogar como convidado" sempre funciona e o jogo fica igual a antes.
Quem já tinha perfil (você e os amigos) **não** passa pelo cadastro: aparece uma vez "Agora existem contas" com
"Ligar ao Google" ou "Depois". Tudo dá para trocar depois: cabine, caminhão e cores na garagem; nome, personagem e a
conta Google em **Opções > Conta**.

**Como testar no PC sem mexer no seu perfil** (Git Bash, na raiz do projeto):

```
godot --path game -- --onboarding
```

Abre a primeira abertura num perfil de teste (o seu perfil, o seu nome e a sua conta não mudam). Para abrir direto num
passo: `--onboarding=name`, `character`, `cab`, `body`, `colors` ou `summary`. O que você deve ver:
1. Boas-vindas. Sem a configuração do Supabase, o botão do Google fica cinza com o aviso
   "Login com Google indisponível nesta versão". Toque em "Jogar como convidado".
2. Nome: "Seguir" com o campo vazio ou com palavrão mostra o motivo em amarelo; "Sortear" dá um apelido.
3. Escolha o personagem. Na cabine, tocar na "Americana (loja)" só mostra a mensagem. As outras trocam o caminhão
   à direita na hora.
4. Baú pequeno e baú médio trocam o caminhão. Nas cores, as 4 combinações de branco e grafite.
5. "Para a estrada" abre a Campanha.

**No celular (APK de teste, quando o coordenador gerar):** como o seu celular já tem perfil, aparece só "Agora existem
contas". Para ver o cadastro inteiro: Opções > Conta > "Ver o cadastro de novo (teste)" e volte ao menu inicial
(isso troca cabine, caminhão e cores pelo que você escolher lá; dá para voltar na garagem).

**Para o Google funcionar (passos no painel, uma vez):** estão em `docs/conta/README.md`, seção "Login no jogo
(T-456)": criar `game/data/account/client_config.json` com a URL e a chave **publicável** (`sb_publishable_...`,
nunca a secreta), pôr os 2 endereços de volta em Redirect URLs, ligar Anonymous sign-ins, Manual linking e Google
(Client ID do Google Cloud) e rodar `docs/conta/migracoes/002_start_bodies_bau_medio.sql`. Depois disso, no PC,
"Entrar com Google" abre o navegador; entre com a conta e volte ao jogo.

**Perguntas:**

**(1) Cores do cadastro.** O plano falava em 8 combinações prontas. Mas as cores dão Destaque e as raras pedem Fama
(vermelho e azul 10, rosa e jade 30, dourado 60). Com Fama 0 só branco e grafite são liberados, então ficaram
**4 combinações**. Prefere assim (as outras na garagem, com Fama) ou quer liberar algumas cores no cadastro (isso dá
Destaque de graça no começo)?

**(2) Baú pequeno × baú médio.** Hoje os dois têm a mesma massa e a mesma agilidade; só muda a carga (6 t × 12 t).
Assim, quase todo mundo vai escolher o médio. Quer dar alguma vantagem ao pequeno (mais leve, mais ágil) ou está bom?

**(3) Google no celular.** Hoje o "Entrar com Google" do celular usa o navegador (entra e volta ao jogo). O jeito nativo
do Android (a janelinha do Google) precisa do **nome do pacote definitivo**, que você ainda vai informar. Pode seguir
assim no teste?
**Respondida em 2026-11-17 (T-457):** pacote `com.gdm.chromedynasty` e Google nativo no celular (seção abaixo).

## T-457 · pacote com.gdm.chromedynasty e Google nativo no celular (2026-11-17) — A CONFERIR

**O que mudou:**
- O app Android agora se chama, por dentro, **`com.gdm.chromedynasty`**. Para o celular ele é **OUTRO app**: o antigo
  (`com.marco.kaidobakuso`) continua instalado ao lado e o save local dele **não passa sozinho** para o novo. Pode
  desinstalar o antigo quando quiser (isso apaga o save dele).
- "Entrar com Google" no celular abre a **janela de contas do Google do próprio celular** (sem navegador). Se ela não
  puder ser usada (falta configurar, conta errada no Google Cloud etc.), o jogo abre o navegador como antes. Se você
  fechar a janela do Google, nada mais abre. "Jogar como convidado" continua sempre funcionando.
- A exportação do APK passou a usar o Gradle (é o que permite o plugin do Google). Mesmo celular mínimo: Android 8 (API 26).

**O que você precisa conferir/fazer antes de testar o Google (uma vez):**
1. **Google Cloud → APIs e serviços → Credenciais → o Client ID do tipo Android:** o nome do pacote tem que ser
   exatamente **`com.gdm.chromedynasty`** e a impressão SHA-1 tem que ser
   **`1D:CB:6A:65:B8:5A:15:96:2B:CA:4B:09:90:EB:1D:2C:DA:03:67:06`** (é a chave de debug deste PC, que assina o APK de
   teste). Se o seu Client ID Android tiver outro pacote ou outro SHA-1, edite ou crie outro. Ele precisa estar no MESMO
   projeto do Client ID Web. Chave de release ainda não existe: quando existir, cria-se mais um Client ID Android com o SHA-1 dela.
2. **Tela de consentimento OAuth:** se estiver em modo "Teste", inclua o seu e-mail Google em "Usuários de teste".
3. **Web Client ID no jogo:** abra `game/data/account/client_config.json` (se ainda não existe, copie o
   `client_config.example.json`) e preencha `"google_web_client_id"` com o Client ID **Web** (termina em
   `.apps.googleusercontent.com`; não é segredo; **não** cole o "Client secret"). Junto, `url` e `publishable_key` do
   Supabase (passo da T-456). **Hoje esse arquivo não existe no PC, então o APK de teste desta tarefa sai SEM o Google
   configurado**: o botão do Google fica cinza. Depois de preencher, peça um APK novo.
4. **Supabase → Authentication → Sign In / Providers → Google:** o Client ID Web deve estar no campo "Client IDs";
   "Skip nonce checks" desligado.

**Como testar no celular (com o APK novo e o passo 3 feito):**
1. Instale o APK (é um app novo; o ícone tem o mesmo nome). Abra: aparece "Entrar com Google" / "Jogar como convidado".
2. Toque em "Entrar com Google": deve subir a janela do Google com as suas contas. Escolha uma. O jogo diz que entrou e segue para o cadastro.
3. Se em vez da janela abrir o navegador, algo da configuração não bate. Com o cabo, `adb logcat -s godot` mostra a
   linha `GOOGLE_NATIVE: <motivo> -> usando o navegador` (me mande a linha).
4. Teste também: tocar no Google e fechar a janela (deve só voltar ao botão); Opções > Conta > Sair e entrar de novo.

**Perguntas:**
**(1)** Me passe o **Web Client ID** (ou cole você no `client_config.json`) para eu gerar o APK com o Google ligado.
**(2)** O seu Client ID Android já está com `com.gdm.chromedynasty` + o SHA-1 acima?

## T-458 · pinturas dos caminhões da Miyuki Kanzaki, do Ren Kurogane e do Renji Kuroda (2026-11-17) — A CONFERIR

**O que entrou:** as suas 12 imagens (4 de cada chefe) viraram 9 peças, 3 por chefe (o Mural é uma peça só, com um
desenho em cada lado). Cada pasta tinha 2 imagens largas (os dois lados), 1 quase quadrada (traseira) e 1 comprida em pé
(teto), então **nenhuma ficou sobrando**. Nada foi espelhado nem cortado; as suas imagens originais continuam nas pastas.

| Chefe | Mural (laterais) | Pintura da traseira | Pintura do teto |
| --- | --- | --- | --- |
| Miyuki Kanzaki | "Kanzaki · Gueixa dourada sob as cerejeiras" (esquerdo: kanji 美; direito: kanji 雅) | "Kanzaki · Princesa das cerejeiras" (kanji 姫) | "Kanzaki · Jardim ao luar" |
| Ren Kurogane | "Kurogane · Fênix neon sob a lua" | "Kurogane · Fênix elétrica na lua cheia" | "Kurogane · Fênix subindo para a lua" |
| Renji Kuroda | "Kuroda · Dragão oriental entre as montanhas" | "Kuroda · Olhar do dragão na tempestade" | "Kuroda · Escamas de dragão e nuvens douradas" |

Pela sua regra, são **lendárias** e vêm **de graça** depois de vencer o chefe **pela 2ª vez**: Ren na fase 4 e na
revanche (fase 9), Miyuki na fase 5 e na revanche (fase 10). O **Renji** só aparece uma vez (fase 11), então as dele vêm
na **1ª vitória**. À noite, os olhos, a lua, as lanternas e os kanji dourados acendem um pouco, como nos outros murais.

**Conferir as imagens** (pasta `docs/capturas_t458/`):
- `kanzaki_caminhao_dia.png`, `kurogane_caminhao_dia.png`, `kuroda_caminhao_dia.png`: lado esquerdo, lado direito,
  traseira, teto e um caminhão menor (canter).
- os mesmos com `_noite`: as 4 vistas à noite e o caminhão de Lona verde (a pintura vai na lona).
- `kanzaki_garagem.png`, `kurogane_garagem.png`, `kuroda_garagem.png`: na garagem, destravadas (dia e noite).
- `garagem_travada.png`: sem as vitórias, o cartão mostra o cadeado e "Vença Miyuki Kanzaki pela 2ª vez" (Renji:
  "Vença Renji Kuroda").

**Montar o caminhão de um chefe (editor de rivais):**
1. Abra o jogo, ligue o **Modo Criador** e entre no **editor de rivais**. Escolha o chefe (Ren Kurogane, Miyuki Kanzaki
   ou Renji Kuroda) e o nível.
2. Na garagem do rival, vá em **DECORAÇÃO → PEÇAS → LATERAIS → Mural**, toque no filtro **WALLPAPERS** (ou TODOS) e
   escolha a peça com o sobrenome do chefe ("Kanzaki ·", "Kurogane ·" ou "Kuroda ·"). No editor elas aparecem liberadas.
3. **TRASEIRA → Pintura da traseira** e **TETO → Pintura do teto** (o teto só aparece em baú fechado, Lona verde,
   graneleira e caçamba com lona).
4. Salve o nível como sempre e gire o caminhão para ver os dois lados.

**Na garagem normal (jogador):** as 9 aparecem nos mesmos lugares, com cadeado. Com o **Modo de teste** (Opções >
Avançado) ficam liberadas para experimentar no seu caminhão.

**Decidir:**
1. **Valores**: usei os valores ATUAIS das pinturas de chefe (iguais às da Reika Nakamura, do Takeshi Mori e do Daigo Tanaka desde 15/11):
   mural ¥90.000 / +52, traseira ¥45.000 / +30, teto ¥36.000 / +24. (O pedido falava em 60.000 / 30.000 / 24.000, que
   eram os valores antigos.) Confirma?
2. **Lados da Miyuki**: os nomes das imagens não diziam o lado. Pus "Elegância sob as cerejeiras do Japão" (kanji 美 à
   esquerda) no **lado esquerdo** e "Gueixa sob Cerejeiras Douradas" (kanji 雅 à direita) no **lado direito**: assim o
   kanji fica perto da cabine nos dois lados e o rosto dela olha para a frente. No Ren e no Renji a cabeça da fênix e do
   dragão aponta para a frente do caminhão nos dois lados. Quer trocar algum lado?
3. **Teto do Renji**: "Escamas de Dragão e Nuvens Douradas" é um padrão sem frente nem trás (ficou bonito em cima do
   baú). Ok?

O que pode dar errado: se uma pintura não aparecer no editor de rivais, confira o tipo de carga (o teto não existe na
caçamba aberta nem no tanque). Para ver no celular é preciso um APK novo (+5 MB).

## T-458 · APROVADA pelo Marco (2026-11-17)
Preços mantidos (¥90.000/+52, ¥45.000/+30, ¥36.000/+24), Miyuki 美 esquerda / 雅 direita e teto de escamas do Renji aprovados. Nada mais a conferir.

## T-459 · APK final com Google nativo (2026-11-17) — A CONFERIR NO CELULAR
APK: `D:\DEV\dekotora-legends\dekotora-legends\builds\chrome-dynasty-final-2026-11-17-gdm.apk` (386.859.738 bytes, protocolo 35, commit a48b97a1, SHA-256 `dfce932e59124fad0c1fb594e3b6b08788f51be59277a6b2ee710c5f7e88ad4c`).
Instalar (app novo ao lado do antigo, pacote `com.gdm.chromedynasty`): copiar para o celular e abrir, ou com cabo e depuração USB:
`D:\DEV\android-tools\sdk\platform-tools\adb.exe install -r builds\chrome-dynasty-final-2026-11-17-gdm.apk`.
Roteiro:
1. Abrir o app: tela de entrada sem aviso de config. Tocar em "Entrar com Google": deve abrir a **janela nativa de contas do Android**, sem navegador. Escolher a conta: volta ao jogo logado.
2. Se abrir o navegador: com cabo, `adb logcat -s godot` e mandar a linha `GOOGLE_NATIVE: <motivo> -> usando o navegador`.
3. Tocar em Entrar com Google e **fechar a janela** (voltar): deve voltar ao jogo sem abrir o navegador e sem travar.
4. Opções > Conta > Sair, e depois entrar de novo.
5. Garagem: conferir as pinturas dos chefes (Miyuki, Ren, Renji).
Servidor dos amigos: NÃO ligar `--account=on` até os passos 1 a 4 passarem.

## T-477 · pinturas do caminhão do Daichi Shirogane (2026-11-18) — A CONFERIR

**O que entrou:** as suas 4 imagens da pasta `docs/Personagens/Daichi Shirogane - Yakuza/Pintura Caminha` viraram 3
peças, no mesmo padrão das pinturas da Miyuki, do Ren e do Renji (T-458). O Mural é uma peça só, com um desenho em cada
lado. Nenhuma imagem sobrou, nada foi espelhado nem cortado, e as suas imagens originais continuam na pasta.

| Peça (nome na garagem) | Onde aparece no caminhão | Imagem |
| --- | --- | --- |
| "Shirogane · Samurai oni sob a lua (laterais)" | lado esquerdo do baú | "Samurai Oni sob a Lua Cheia" (kanji 鬼神) |
| (a mesma peça) | lado direito do baú | "Samurai Oni Sob o Kanji Dourado" (kanji 修羅) |
| "Shirogane · Máscara do Oni Rei (traseira)" | portas de trás | "Máscara do Oni Rei Sob a Lua" (kanji 鬼王) |
| "Shirogane · Máscaras oni e o kanji do sangue (teto)" | teto do baú, em pé (a máscara de cima fica perto da cabine) | "Máscara Oni e Kanji do Sangue" (kanji 血) |

Pela sua regra, são **lendárias** e vêm **de graça**. O Daichi aparece uma vez só na Campanha (fase 12), então as 3
vêm na **1ª vitória** contra ele, como as do Renji. Valores: o padrão das pinturas de chefe (mural ¥90.000 / +52,
traseira ¥45.000 / +30, teto ¥36.000 / +24). À noite, os olhos dourados do oni, a lua, as lanternas e os kanji
dourados acendem um pouco, como nos outros murais.

**Conferir as imagens** (pasta `docs/capturas_t477/`):
- `contact_sheet.png`: tudo de uma vez (dia, noite, Canter, Lona verde, garagem).
- `shirogane_caminhao_dia.png`: lado esquerdo, lado direito, traseira, teto e o Canter (caminhão menor).
- `shirogane_caminhao_noite.png`: as 4 vistas à noite e o caminhão de Lona verde (a pintura vai na lona).
- `shirogane_garagem.png`: na garagem, destravadas (dia e noite).
- `garagem_travada.png`: sem a vitória, o cartão mostra o cadeado e "Vença Daichi Shirogane".

**Como testar na garagem (no seu caminhão):**
1. Abra o jogo e ligue o **Modo de teste** (OPÇÕES > Avançado): as pinturas de chefe ficam liberadas para experimentar.
2. Entre na **Garagem** > **DECORAÇÃO** > **PEÇAS**.
3. **LATERAIS > Mural**: toque no filtro **WALLPAPERS** (ou TODOS) e escolha "Shirogane · Samurai oni sob a lua".
   Gire o caminhão: no lado esquerdo deve aparecer o kanji 鬼神 perto da cabine; no lado direito, o kanji 修羅 perto da cabine.
4. **TRASEIRA > Pintura da traseira**: "Shirogane · Máscara do Oni Rei" (máscara de frente com 鬼王 embaixo).
5. **TETO > Pintura do teto**: "Shirogane · Máscaras oni e o kanji do sangue" (o teto só existe em baú fechado, Lona
   verde, graneleira e caçamba com lona).
6. Sem o Modo de teste, as 3 aparecem nos mesmos lugares com cadeado e o texto "Vença Daichi Shirogane".

**Montar o caminhão do Daichi (editor de rivais):** Modo Criador > editor de rivais > Daichi Shirogane > garagem do
rival > os mesmos passos 2 a 5 (no editor elas aparecem liberadas). Salve o nível como sempre.

**Decidir:**
1. **Lados**: os nomes não diziam o lado. Pus "Samurai Oni sob a Lua Cheia" no **lado esquerdo** e "Samurai Oni Sob o
   Kanji Dourado" no **lado direito**: nos dois lados o kanji fica perto da cabine e o samurai olha e aponta a espada
   para a frente do caminhão. Quer trocar?

O que pode dar errado: se uma pintura não aparecer, confira o tipo de carga (o teto não existe na caçamba aberta nem
no tanque). Para ver no celular é preciso um APK novo (+1,7 MB).

## T-461 · vozes no celular e escolha da voz (2026-11-18) — A CONFERIR NO CELULAR

O que mudou: os chefes agora falam nos diálogos da Campanha (antes nenhum arquivo era achado), os bots só usam vozes que
têm áudio, a voz do rival é lida durante a tela de carregamento, o chefe fala até 700 m de distância no duelo (com som de
rádio), e há um passo novo no cadastro, "SUA VOZ NO RÁDIO", para escolher a sua voz (também na garagem, Mecânica >
Buzina), com OUVIR e legenda.

Teste no celular (APK novo; deixe Opções > Áudio > Volume das vozes alto):

1. **Rival comum (corrida rápida)**: jogue uma corrida rápida e encoste nos outros caminhões. Deve ouvir os bots falando
   em japonês, com a legenda embaixo.
2. **Chefe na cutscene**: Campanha > CORRER. O diálogo antes da fase deve ter a voz do chefe em cada fala dele; na
   abertura do duelo ele fala quando as faixas com os nomes entram; no fim (ganhando ou perdendo) ele fala de novo na
   tela de resultado e no diálogo de depois.
3. **Botão de voz**: na corrida, toque no botão VOZ (balão). Deve ouvir a SUA voz (a escolhida no cadastro/garagem).

Perguntas:

- **Na corrida, a legenda do rival aparece (nome + frase embaixo) mesmo quando você não ouve nada?** Se aparecer e não
  tocar, mande o logcat (`adb logcat -s godot`): as linhas `VOZ_T461` dizem se o arquivo foi achado e o volume do
  barramento.
- As falas dos diálogos são frases japonesas do mesmo clima (provocação, vitória, derrota) e não a tradução exata da
  legenda. Está bom assim, ou quer gravar falas próprias para cada diálogo no ElevenLabs?
- Faltam gerar 6 vozes (141 falas, lista em `docs/VOZES_FALTANDO.md`). Quer gerar agora ou deixar essas vozes de fora?

## 2026-11-18 · T-479 · Molduras dos chefes — PRECISA MARCO (etapa 1, nada mudou nas telas ainda)

O que olhar (abra no Windows, clicando duas vezes):

1. `docs/capturas_t479/folha_contato.png` — as 12 molduras com o retrato de cada chefe: N1 ao lado da N2, redonda e
   retangular, em fundo escuro e fundo claro. Última linha = moldura genérica (sem retrato).
2. `docs/capturas_t479/folha_<chefe>.png` — cada chefe em tamanho grande.
3. `docs/capturas_t479/animacao_n2.gif` — o brilho que passa e o detalhe que se mexe nas N2 (abra no navegador).

Perguntas:

- **A. Aprova as 12 molduras?** Diga por chefe o que trocar (ex.: "Takeshi N2 com menos lanternas", "dragão do Daichi
  mais grosso"). Temas e motivos em `docs/MOLDURAS_CHEFES.md`, seção 3.
- **B. Kanji no selo das N2 (鋼 鬼 祭 風 花 季 黒)?** A regra antiga (T-309) era "nenhum kanji na interface". Opções:
  (1) aprovar como exceção, igual ao selo 爆走 do logo; (2) tirar o kanji e deixar o selo vazio. Se aprovar, os kanji
  ainda precisam de revisão de nativo (`docs/REVISAO_JAPONES.md`).
- **C. Reika Nakamura**: a N1 ficou com chamas-fantasma ROSA (a cor dela), não azul-violeta (que é a cor do Ren). Ok?
- **D. Campanha**: hoje a foto grande do chefe fica à ESQUERDA; você pediu o card do chefe à DIREITA. Na etapa 2 a da
  esquerda sai ou fica?

Depois do seu OK a etapa 2 aplica as molduras nas telas (lista em `docs/MOLDURAS_CHEFES.md`, seção 7) e mede o FPS no
celular.

## T-463 · música na frente: "a música é a energia do jogo" (2026-11-18) — A CONFERIR (PC e celular)

O que mudou: todas as músicas tocam no mesmo nível (os seus arquivos não mudaram; o jogo soma um ganho medido em cada
faixa), a música da fase ficou ~5,5 dB mais alta, o motor ~4,5 dB mais baixo e com um "EQ" que tira só os médios-graves
que cobriam a música, o vento/estrada foram para um barramento próprio mais baixo, e quando alguém fala a música abaixa
só 4 dB (antes 7) e volta em 1/4 de segundo. Medições e gráficos: `docs/audio_t463/README.md`.

**Como ouvir a diferença no PC (antes x depois):**

1. Abra um terminal na pasta do projeto e rode o jogo com a mistura de ANTES:
   `D:\DEV\Godot\Godot_v4.7.2-stable_win64.exe --path game -- --mix=old`
   Jogue uma fase da Campanha (ex.: fase 1) por ~1 minuto depois do verde. Preste atenção na música.
2. Feche e rode de novo SEM o `-- --mix=old` (a mistura nova):
   `D:\DEV\Godot\Godot_v4.7.2-stable_win64.exe --path game`
   Jogue a mesma fase.
3. O que deve soar no depois:
   - a música da fase na frente, com a batida e a melodia claras mesmo com o pé no fundo;
   - o motor ainda presente (o ronco grave continua), mas atrás da música, sem "embolar" o meio do som;
   - quando o rival fala, a música dá só uma leve abaixada e volta rápido (não some mais);
   - o menu e a abertura do jogo (assinatura) no mesmo volume que as músicas das fases;
   - nada "estourando" (chiado ou som rachado) nas batidas fortes com música alta.

**No celular:** precisa de APK novo (não gerei). Teste o mesmo roteiro com o alto-falante do celular e com fone.

**Opções > Áudio:** agora são 4 sliders: Música, Motor (novo), Efeitos, Vozes. Se você nunca mexeu neles, já
começam nos valores novos (Música 100%, Motor 75%, Efeitos 85%, Vozes 100%). Se já tinha mexido em algum, ele fica
como você deixou (o vento/estrada seguem o slider de Efeitos).

**Perguntas para você:**

1. A música da fase ficou no volume certo em relação ao motor? (Se quiser mais ou menos, eu mudo o padrão do Motor ou
   da Música; é um número em `game/data/audio/audio_mix.tres`.)
2. As falas dos rivais continuam fáceis de entender por cima da música?
3. O motor perdeu "peso" demais? (Dá para cortar menos o 100 Hz/320 Hz.)

## T-464 · vibração no celular (2026-11-18) — A CONFERIR NO CELULAR
Precisa de APK novo. Em Opções > Controles, ligue "Vibração do celular", faça uma corrida e confira:
1. Contagem: um toque curto por segundo e um toque forte e longo no "LARGOU".
2. Encostar de leve num caminhão: toque curto e fraco. Raspar na lateral: quase nada.
3. Batida forte: vibração longa e forte. Peça quebrando: vibração forte.
4. Várias batidas seguidas: nunca vira zumbido contínuo (no máximo 1 a cada 150 ms).
5. Desligue a opção: nenhuma vibração em lugar nenhum. Tela de vitória: carimbo vibra quando a opção está ligada.
Pergunta: a força está boa, fraca ou forte demais? (Ajustes em `haptics.gd` e `haptic_strength`/`haptic_amplitude` do TruckFeel.)

## T-466 · todas as caixas de diálogo no padrão do jogo (2026-11-18) — PRECISA MARCO (aprovação visual)

Olhe primeiro a folha `docs/capturas_t466/contact_sheet.png` (cada diálogo no PC 960x540 e na largura do celular 1200x540,
mais 3 no menu de verdade). Lista completa e regras: `docs/DIALOGOS.md`.

Como ver cada um no jogo (abra pelo editor ou pelo APK; nada disso mexe no seu perfil se você CANCELAR):
1. **NOVA CARREIRA**: menu > Diário de direção > levante a tampa vermelha de NOVA CARREIRA. Deve aparecer a placa de aço com
   faixa vinho, fita zebrada, o aviso com lâmpada vermelha, CANCELAR (com o anel dourado do foco) e SIM, RECOMEÇAR (tecla vinho).
   Toque CANCELAR: a tampa desce. Teste também Esc no PC e o Voltar do celular: deve cancelar.
2. **APAGAR PERFIL**: Opções > Conta > APAGAR PERFIL. Mesmo diálogo ("Apagar o perfil e recomeçar?"). CANCELAR = nada muda.
3. **APAGAR modelo salvo**: Garagem > Modelo > Salvos > escolha um modelo > APAGAR. Pergunta com o nome do modelo.
4. **Tanque vazio**: só com a economia nova ligada (`-- --eco=combustivel`) e o tanque zerado. CORRIDA RÁPIDA em neon, ESPERAR.
5. **Prêmio da Campanha**: vença uma fase pela 1ª vez; ao voltar, depois do diálogo, aparece PRÊMIO DA CAMPANHA (a tela
   de prêmio completa vem na T-467).
6. **Escolha do piloto**: Opções > Conta > Trocar personagem (Esc / Voltar fecha sem trocar). Na 1ª Campanha não tem como pular.
7. **Diálogo da Campanha**: CORRER numa fase. A caixa de baixo agora é a placa de aço com rebites e PULAR é uma tecla.
8. No celular: confira que nada fica embaixo do entalhe (notch) e que os botões têm bom tamanho para o dedo.
9. Opções > Gráficos > Reduzir efeitos da interface ligado: o diálogo aparece só com um esmaecer (sem "crescer").

Perguntas:
- O visual dos diálogos está aprovado? (cores, tamanho do texto, posição dos botões)
- **Kanji no título**: hoje não aparece (regra "sem japonês na interface", T-309). Quer liberar como exceção (junto com o
  selo das molduras da T-479)? Veja `docs/capturas_t466/kanji_960.png`.

## T-483 · vozes dos 7 chefes: entrada e vitória sempre (2026-11-19) — A CONFERIR NO CELULAR

O que mudou: os arquivos dos chefes já estavam todos certos; o que falhava era a regra de quando eles falam. Agora a fala
de entrada, de vitória e de derrota do chefe toca SEMPRE (antes o Takeshi, a Miyuki, o Renji e o Daichi às vezes ficavam
calados, e a fala de chegada sumia se o chefe tinha acabado de falar). Detalhes: `docs/AUDITORIA_VOZES_CHEFES.md`.

Teste de 3 minutos no celular (APK novo; Opções > Áudio > Volume das vozes alto; modo de teste da Campanha ou save
com as fases abertas):

1. **Intro**: Campanha > escolha uma fase de cada chefe que você já tem aberta (1 Daigo, 2 Reika, 3 Takeshi, 4 Ren,
   5 Miyuki, 11 Renji, 12 Daichi) > CORRER. Na abertura do duelo, quando as faixas com os nomes entram, o chefe fala.
   Nas fases 6 a 10 ele fala uma frase de revanche; nas 11 e 12, de último chefe.
2. **Entrada curta**: perca e entre de novo na MESMA fase logo em seguida (a abertura fica curta): o chefe tem de falar na
   largada mesmo assim (era aqui que o Daichi e o Renji ficavam mudos).
3. **Vitória e derrota**: termine uma corrida ganhando e outra perdendo. Na hora da chegada o chefe fala (derrota dele /
   vitória dele) e, uns segundos depois, a reação dele na tela de resultado também fala, sem as duas vozes juntas.

O que pode dar errado: se a legenda aparece e não sai som, mande o logcat (`adb logcat -s godot`, linhas `VOZ_T461`).

## T-484 · escolha da sua voz: abas MASCULINAS e FEMININAS (2026-11-19) — A CONFERIR (PC e celular)

O que mudou: a lista de vozes do cadastro e da garagem virou cartões em duas abas, **MASCULINAS** e **FEMININAS**. Cada
cartão tem um alto-falante, o nome "Voz 1, Voz 2…" e um triângulo (▶) para ouvir. Não aparece mais nenhum nome técnico
e as 7 vozes dos chefes nunca aparecem para o jogador. Prints: `docs/capturas_t484/contact_sheet.png`.

Teste de 5 minutos (no PC: rode o jogo pelo Godot, F5; no celular: APK novo):

1. **Cadastro** (só para ver, não mexe no seu perfil): no PC rode
   `D:\DEV\Godot\Godot_v4.7.2-stable_win64.exe --path game -- --onboarding=voice` na pasta do projeto. Abre o passo
   "SUA VOZ NO RÁDIO" com a aba MASCULINAS aberta e a Voz 1 escolhida (lâmpada verde "SUA VOZ").
2. **Ouvir**: toque no triângulo da Voz 3. Deve tocar "Abre caminho! Vou mostrar a alma do Dekotora!" em japonês, as
   ondinhas do alto-falante acendem em âmbar e a legenda aparece dentro do cartão. Ouvir NÃO troca a sua voz.
3. **Escolher masculina**: toque no meio do cartão da Voz 5. A moldura fica dourada, aparece "SUA VOZ" e ela fala.
4. **Escolher feminina**: toque em FEMININAS, ouça 2 vozes no triângulo e toque no cartão da que gostar.
5. **Garagem**: no jogo normal, Garagem > MECÂNICA > BUZINA, role a lista da esquerda até o fim ("Voz do piloto"): as
   mesmas abas e cartões. Escolha uma voz, entre numa corrida e aperte o botão VOZ (tecla V no PC): fala com a voz nova.

Para decidir (PRECISA MARCO):
- **Nomes das vozes**: hoje só "Voz 1, Voz 2…". A proposta de nomes está em `docs/NOMES_VOZES.md` (ex.: "Rouco de
  Kanto", "Serena") e o print `docs/capturas_t484/cadastro_nomes_1200.png` mostra como fica. Aprovar, trocar ou deixar só
  os números?
- **Gênero "a confirmar"**: nenhuma voz ficou nessa lista (todas tinham o gênero claro). Se ouvir alguma na aba errada, avise.

O que pode dar errado: se a legenda aparece e não sai som, confira Opções > Áudio > Vozes; no celular mande o logcat
(linhas `VOZ_T461`, onde = `amostra`).

## T-485 · menu de PERFIL: foto, nome, voz e Carreira (2026-11-19) — A CONFERIR (PC e celular)

O que mudou: no menu principal, no canto de cima, apareceu **a sua foto com o seu nome**. Tocar nela abre o PERFIL,
com 4 abas: **FOTO** (galeria de avatares ou uma foto sua), **NOME**, **VOZ** e **CARREIRA** (seus números). A foto
aparece também na abertura do duelo, no mapa da Campanha e na tela de vitória/derrota. Prints:
`docs/capturas_t485/contact_sheet.png` e a galeria em `docs/capturas_t485/galeria_avatares.png`.

Teste de 5 minutos (PC: Godot, F5; celular: APK novo):

1. **Abrir**: no menu principal toque na foto do canto de cima (ao lado do DINHEIRO). Abre o PERFIL na aba FOTO.
2. **Trocar a foto pela galeria**: toque num avatar (ex.: o de topete e óculos). Ele ganha o aro dourado e a lâmpada
   verde, e a foto grande da esquerda muda na hora. VOLTAR: a foto do canto do menu também mudou.
3. **Foto sua**: toque em "Usar foto do celular" (no PC, "Usar foto do PC"). Abre o seletor de arquivos do próprio
   aparelho; escolha uma foto. Ela aparece cortada em círculo e escolhida. "Remover foto" volta para a galeria.
   (Se o celular não abrir o seletor, aparece "Este aparelho não abriu o seletor de arquivos": me avise.)
4. **Nome**: aba NOME, apague e escreva um nome novo, toque em TROCAR NOME. Deve dizer "Nome trocado". Tente um
   palavrão ou só 2 letras: deve recusar e explicar por quê. A 2ª troca também é grátis (o custo está desligado).
5. **Voz masculina e feminina**: aba VOZ, toque no triângulo para ouvir, toque no cartão de uma voz MASCULINA; depois
   abra FEMININAS e escolha uma. Na próxima corrida o botão VOZ fala com ela.
6. **Carreira**: aba CARREIRA. Os números contam até o valor. Os que o jogo ainda não guardava aparecem com `*` e a nota
   "contado desde a versão 0.1.0". Faça uma corrida e volte: "Disputadas" sobe 1.
7. **Duelo e resultado**: comece uma fase da Campanha: na faixa de baixo da abertura, o seu lado mostra a sua foto e
   o seu nome; no fim, a faixa VITÓRIA/DERROTA mostra a sua foto e o nome.

Para decidir (PRECISA MARCO):
- **Custo da troca de nome** depois da primeira: quanto e em que moeda? (hoje desligado e preço 0)
- **Foto própria no multiplayer**: hoje os outros veem só o avatar da galeria (a foto fica no aparelho). Liberar?
- **Aprovar os avatares**: os 12 bustos são provisórios, feitos por código. Quer trocar por arte própria? Basta trocar o
  arquivo em `game/data/profile/avatars.tres` (explicado em `docs/PERFIL.md`).

O que pode dar errado: no celular o seletor de fotos pode devolver um arquivo que o jogo não consegue ler (aparece a
mensagem e nada trava); protocolo de rede subiu para 37: PC e celular precisam da mesma versão para jogar online.

## T-462 · desempenho no celular: carregamento e travadinhas (2026-11-19) — A CONFERIR (celular)

O que mudou para você ver (precisa do APK novo que o coordenador gera):

1. **Tela de carregamento viva até o fim**: indo para a corrida, a barra anda de verdade e as dicas trocam o tempo todo
   (antes a tela ficava parada vários segundos). No fim ela segura um pouco mais (é o jogo "aquecendo" os gráficos) e a
   abertura do duelo começa **lisa**, sem as engasgadas do primeiro segundo.
2. **Abrir o jogo e entrar na garagem**: a tela de carregamento não fica mais parada em 74%; ela segura até o menu (ou a
   garagem) estar pronto para desenhar sem travar.
3. **Batidas sem engasgo**: faíscas, pedaços, fumaça e o carro acidentado já estão prontos desde a largada.
4. Nada mudou na aparência (mesma estrada, mesmas luzes e sombras). Se notar QUALQUER diferença visual, me avise.

Roteiro de medição no celular: `docs/DIAG_CELULAR_2026-11.md`, seção 8 ("Desempenho (T-462)"), parte "Roteiro".

Perguntas para você:
- **P1**: indo para a corrida, a tela de carregamento anima o tempo todo? A abertura do duelo começa sem engasgar?
- **P2**: quanto tempo (relógio do celular) do toque em CORRER no fim do diálogo até a abertura do duelo aparecer?
  E de abrir o jogo até o menu? E do menu até a garagem?
- **P3** (decisão, só se o celular ainda travar na corrida): aceita tirar, na qualidade **Média**, (a) a luz de farol
  do RIVAL à noite (o farol dele continua aceso, só não ilumina o chão) e/ou (b) o brilho (glow) da tela? São as
  candidatas mais prováveis no modo do celular (cada luz extra = mais uma passada nos objetos; o glow = uma tela cheia
  a mais); o custo exato só o seu celular mostra. Hoje nada disso foi mexido.

## T-487 + T-488 · loja, gemas, Passe, VIP, kits, termos legais e demo (2026-11-19) — PRECISA MARCO (só documentos)

Nada mudou no jogo. São 3 documentos para ler e decidir (comece pelo resumo de cada um):
- `docs/LOJA_PROPOSTA.md`: a proposta da loja. A seção **"Decisões do Marco"** (logo depois do resumo) mostra o que já ficou
  decidido com as suas respostas; a **seção 9** tem o que falta.
- `docs/TERMOS_LEGAIS.md`: todos os termos que o jogo precisa, os rascunhos dos textos e a **tela de idade com o termo de
  autorização do responsável** que você pediu (seção 2). A seção 6 é a lista para levar ao advogado.
- `docs/LOJA_LACUNAS_E_DEMO.md`: o que já existe no jogo, o que falta (com tamanho de cada parte) e a proposta da **demo**.
- Rascunhos das telas da loja: abra `docs/loja_mockups/*.svg` no navegador.

**Aplicado com as suas respostas:**
- Acelerar automático: **grátis para todos, em todos os modos** (saiu do VIP; a T-465 muda de escopo).
- Passe: quem terminou ganha **só iene** depois do nível 50 (proposta: 2.500 ¥ a cada 600 XP, mesmo teto diário). Nada que
  foi ganho se perde; o Passe antigo continua aberto para quem não terminou.
- Passe Premium: você respondeu "sim"; entendi **US$ 7,99 / R$ 39,90**, só com dinheiro real. **Confirme.**

**Aplicado por sugestão (você disse "pode aplicar suas sugestões"; dá para desfazer):**
- Estorno de um pacote de gemas **tranca de novo** os itens comprados com essas gemas (os mais recentes, até o saldo voltar a zero).
- Gema **nunca** recupera o pagamento de uma corrida (só anúncio, quando houver): gema nunca vira iene.

**Para você decidir (resumo):**
- **D1 Destaque** (`LOJA_PROPOSTA.md` 1.3.1): regra "o que se ganha jogando pode passar do teto; o que se compra nunca".
  Pinturas-prêmio ficam como estão (+2,6 de Fama por vitória); peças vendidas nos kits cortadas ao teto; itens só visuais
  ganham o Destaque de uma peça parecida da loja (deques do Passe 30, rodas 16). Aprova?
- **D2 Peças dos chefes 1–5** (2.4): recomendo a opção **D** (1 peça nova de verdade por chefe + 3 variantes com brasão;
  ~1 tarefa difícil + 1 média; kit a 500 💎). Ou A (Blender), B (Meshy, espera os créditos de 10/12) ou C (só variantes)?
- **D3 VIP** (6.1): no lugar do acelerar automático, **vale diário de oficina** (1 conserto na hora por dia, comum/incomum)?
  Preço **US$ 2,99/mês (R$ 14,90)** em vez de US$ 4,99?
- **D4 Menores** (`TERMOS_LEGAIS.md` 2 e 7): bloquear menores de 13; de 13 a 17, **online e compras desligados** até o
  responsável autorizar na tela do termo (com um PIN). Concorda? Pessoa física ou MEI? Qual e-mail de suporte?
- **D5 Demo** (`LOJA_LACUNAS_E_DEMO.md` b): recomendo **sem nenhuma compra com dinheiro real**, no mesmo app, com a loja de
  ¥ inteira e **3 chefes com os 2 níveis** (para ganhar as pinturas). Com online ou offline? Economia nova sem combustível?

Como conferir: só leitura (nada para rodar). Se quiser refazer as tabelas, use o Python 3.13 (o do PATH está quebrado):
`"/c/Users/Marco Aurelio Luz/AppData/Local/Programs/Python/Python313/python" -I docs/economia/loja_catalogo.py`.

## T-489 · loja no beta "Em breve" e telas da loja de teste (2026-11-21) — A CONFERIR

Nada mudou no jogo de verdade: no beta o jogador vê só "Em breve". As telas da loja existem em modo de teste (o compra_real segue desligado).

**Como abrir cada tela** (uma linha, na pasta do projeto):
`D:\DEV\Godot\Godot_v4.7.2-stable_win64_console.exe --path game --resolution 960x540 res://tools_dev/dialogos_demo_t466.tscn -- --dlg-case=shop_loja`

Troque `shop_loja` por: `shop_gemas`, `shop_kits`, `shop_passe`, `shop_vip`, `shop_vagas` ou `shop_confirm`.

**O que ver:**
- Porta "Em breve": só com o botão OK, sem preço.
- `shop_confirm`: tela de confirmação com preço, conteúdo, a frase "Conteúdo fixo. Nada sorteado." e o foco no botão CANCELAR.

**Perguntas para você:**
1. Onde fica o botão LOJA no beta? (a) 4ª faixa pequena junto de Opções, Diário e Sair; (b) placa no topo junto do dinheiro e da Fama; ou (c) nenhum botão?
2. Confirme as regras que eu escolhi (ou mude):
   - (a) estorno revoga só compras feitas com gema paga; o resto sai das gemas grátis.
   - (b) compra por gema respeita a Fama mínima.
   - (c) item pago acima do teto da loja (peso, durabilidade ou Destaque) não ganha preço em gema.

## T-491 · suas respostas da loja aplicadas (2026-11-23) — SÓ VOCÊ PODE FAZER (nenhuma pergunta aberta)

Suas 17 respostas (blocos A a F) estão na tabela "Decisões do Marco (T-491)" no topo de `docs/LOJA_PROPOSTA.md` e em
`docs/DECISOES.md`. Nada mudou no jogo que você joga: tudo continua desligado ("Em breve") e a compra com dinheiro real
continua travada. Os números (Passe US$ 9,99, kits, vagas, limite dos menores, troca de nome 100 💎) já estão nos dados.

**Preços que você fechou (2026-11-23):** Passe Premium **R$ 49,99** (US$ 9,99); VIP **R$ 14,99 por mês** (US$ 2,99 de
referência). Já estão nos dados.

**Leituras que adotei (confirme quando der, sem pressa):**
- Troca de nome: depois da 1ª, **100 💎 também para o VIP**; o VIP só não espera os 30 dias (1 troca por semana).
- A Loja (prédio novo) vende gemas, VIP, kits dos chefes e o Passe, e como extras: vagas de caminhão, itens só de gema
  (pinturas especiais, buzinas, molduras), cabine americana e o histórico de compras. **As peças de ¥ continuam na
  garagem** (lá dá para ver a peça no seu caminhão). Lista completa: `docs/LOJA_PROPOSTA.md`, seção 7.0.
- Preços redondos que eu completei: pacote de 2.875 💎 = R$ 119,90; 6.000 💎 = R$ 249,90; estreia = R$ 9,90.

**Achado:** o jogo ainda **não tem** o acelerar automático em modo nenhum (só uma opção de teste). A T-465 vai fazer a opção
grátis nos modos offline e só VIP no online.

**Só você pode fazer (sem isso nada é cobrado):**
1. Criar o **perfil de pagamentos** no Play Console.
2. Liberar o **plugin oficial de cobrança do Google Play** (com os produtos criados no Console).
3. Definir os **preços finais** no Console (os daqui são referência).
4. Decidir a **primeira temporada** do Passe (data de início e conteúdo).
E: marcar o **advogado antes de ligar qualquer compra** (lista em `docs/TERMOS_LEGAIS.md`, seção 6).

**Tarefas abertas para fazer isso tudo** (no quadro): T-493 vagas de caminhão, T-494 prédio da Loja, T-495 peças dos
chefes 1–5 (Meshy), T-496 VIP completo, T-465 acelerar automático.

Como conferir agora: só leitura. Testes: `godot --headless --path game -s res://tests/run_tests.gd -- --only=shop_t491`.

## T-493 · vagas de caminhão na garagem (2026-11-23) — A CONFERIR (PC) + 1 confirmação

**No jogo que você joga nada mudou:** as vagas estão atrás do interruptor `vagas_caminhao`, desligado. Sem ele a garagem é
igual à de hoje (MODELO abre em Carroceria, sem a parte VAGAS).

**Como ver no PC** (perfil de teste, nunca o seu): no Git Bash, na pasta do projeto,
`bash tools/capture_t493.sh` gera as fotos em `docs/capturas_t493/` (960x540 e 2400x1080). Ou abra direto:
`/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe --path game res://scenes/garage/garage.tscn -- --demo --shop=vagas_caminhao,vip --t493=slots`
(troque `slots` por `view`, `free`, `blocked`, `pick` ou `locked`).

O que você deve ver em **MODELO > VAGAS**:
1. **4 vagas** como plataformas: a 1 com o seu caminhão e **PRINCIPAL**; vaga de gema **bloqueada** (lona, correntes,
   cadeado, preço **800/1.500 GEMAS**); vaga do VIP bloqueada com o **selo VIP**; vaga comprada **livre** (plataforma vazia
   com "+" e **Adquirir caminhão**).
2. Toque numa vaga com caminhão: ele aparece na plataforma do galpão, com **DEFINIR COMO PRINCIPAL** e **TIRAR DA VAGA**.
   O principal é o que vai para as corridas.
3. Vaga livre: **ESCOLHER CAMINHÃO** abre a lista de modelos; um que já é seu entra de graça, um novo é comprado com ¥ e
   Fama. Ele **não** vira o principal sozinho.
4. `--t493=locked`: o VIP acabou com 4 caminhões: a janela **O VIP ACABOU** pergunta qual fica trancado (sem escolher,
   fica o usado há mais tempo). O trancado aparece com correntes e cadeado em cima.

**Confirme quando der (decisões técnicas que eu tomei):**
- "Um caminhão" = um **modelo de carga numa vaga** com a cabine e a montagem dele. Os modelos grátis (baú médio, leve,
  longo, Canter, graneleira) servem a qualquer caminhão; quem já tinha caminhões de homenagem comprados ganha uma vaga para
  cada um (cortesia, para sempre).
- Para **editar** um caminhão, ele precisa ser o principal (o de outra vaga você vê na plataforma e define como principal).
- O **motor, turbo e escape** continuam do perfil (iguais para todos os caminhões), como hoje.

Testes: `godot --headless --path game -s res://tests/run_tests.gd -- --only=fleet_t493` e `-- --only=garage_fleet_t493`.
Revisto na T-500: ver a seção T-500 (caminhão = cabine + baú, editar qualquer caminhão, mecânica por caminhão).

## T-500 · caminhão = cabine + baú, editar qualquer caminhão, mecânica por caminhão (2026-11-24) — A CONFERIR (PC)

**No jogo que você joga nada mudou:** continua tudo atrás do interruptor `vagas_caminhao`, desligado.

**O que mudou em relação à T-493 (as suas 3 respostas):**
1. **Caminhão = cabine + baú.** Cada cabine paga e cada baú pago fica em **um** caminhão por vez (os grátis, ilimitados).
   Hoje todas as cabines são grátis, então só os baús de homenagem (alumínio, lona, rosa, tanque, caçamba) contam.
   Trocar o baú mantém a cabine; trocar a cabine mantém o baú. O Canter já vem com a cabine dele.
2. **Editar qualquer caminhão** sem torná-lo principal. **Principal** agora quer dizer só "o caminhão da corrida".
3. **Mecânica de cada caminhão** (motor, turbo, escape, freio-motor, pneus, buzina).

**Como ver no PC** (perfil de teste, nunca o seu): no Git Bash, na pasta do projeto,
`bash tools/capture_t500.sh` gera as fotos em `docs/capturas_t500/` (960x540 e 2400x1080). Ou abra direto:
`/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe --path game res://scenes/garage/garage.tscn -- --demo --shop=vagas_caminhao,vip --t500=slots`
(troque `slots` por `editing`, `mech`, `in_use` ou `pick`). No caso de teste, a vaga 1 tem o baú rosa com V8 (principal) e
a vaga 2 um baú médio de fábrica.

O que você deve ver:
1. `slots`: **MODELO > VAGAS**, a vaga 2 marcada **EDITANDO**; na ficha, **EDITAR ESTE CAMINHÃO** (o botão aceso),
   **DEFINIR COMO PRINCIPAL** ("só escolhe o caminhão das corridas") e **TIRAR DA VAGA**. Os dados mostram baú, cabine,
   motor e peças daquele caminhão.
2. `editing`: aba PEÇAS editando a vaga 2. Na barra de cima, a placa **EDITANDO · VAGA 2** (no principal ela diz
   **VAGA 1 · PRINCIPAL**). O caminhão na plataforma é o da vaga 2.
3. `mech`: MECÂNICA > Motor da vaga 2: motor de fábrica instalado; o V8 aparece como seu (está no outro caminhão).
4. `in_use`: MODELO > Carroceria da vaga 2: o **baú rosa** diz **EM USO NA VAGA 1** e a ficha oferece **COMPRAR MAIS UM**
   (a cabine fica).
5. `pick`: vaga livre escolhendo o baú: o rosa **EM USO NA VAGA 1**, os grátis entram de graça.
6. Ao **sair da garagem**, a edição volta sozinha para o principal (a corrida usa sempre o principal).

**Decisões técnicas que eu tomei (confirme quando der):**
- **Compatibilidade:** qualquer cabine serve em qualquer baú, menos o Canter (cabine própria, não conta como cabine).
- **Migração da mecânica:** o principal fica com a mecânica de hoje e os outros caminhões criados na migração ganham uma
  **cópia** (até hoje a mecânica era uma só, então cada caminhão anda igual a ontem); caminhão novo sai de fábrica.
- **Motor comprado** continua seu, como as peças: o mesmo V8 pode ir em mais de um caminhão (só cabine e baú pagos são
  "um por caminhão", como você pediu). A saúde do motor/direção continua uma só.
- Ao sair da garagem, o caminhão em edição volta a ser o principal (a garagem sempre abre no principal).

Testes: `godot --headless --path game -s res://tests/run_tests.gd -- --only=fleet_t500` e `-- --only=garage_fleet_t500`.

## T-501 · som do motor de cada cabine (2026-11-24) — SUBSTITUÍDA pela T-505 (ouça a T-505)

Cada uma das 7 cabines agora tem o **seu som de motor**, feito a partir do som principal (o da T-404). Nada novo foi
gerado no ElevenLabs e o Fable não foi usado. O APK não cresce.

**Ouvir sem abrir o jogo:** na pasta `docs/audio_t501/`, toque primeiro `antes_6cil.wav` (o som de hoje) e depois os
`cab_*.wav`, um de cada cabine (26 s cada: lenta, pé no fundo trocando marchas, solta, freia). O Canter tem o seu par:
`antes_leve.wav` e `cab_canter.wav`. O que cada uma deveria parecer está em `docs/audio_t501/README.md`.

**Ouvir no jogo (PC ou celular):**
1. Garagem > MODELO > **Cabine** > toque numa cabine: na ficha, aperte **OUVIR**. Você ouve o motor do caminhão em edição
   com aquela cabine, sem precisar trocar.
2. Troque a cabine do caminhão e faça uma corrida: o som da corrida é o da cabine do caminhão **principal**.
3. Os rivais também soam pela cabine que mostram (a americana de um rival soa grave e rouca).

**O que você deve ouvir:**
- **Cara chata** (a padrão): mais abafada e encorpada que antes.
- **Japonesa alta**: mais fina, o tom sobe mais com o giro, turbina mais clara.
- **Curta japonesa**: aguda e anasalada.
- **Americana**: bem mais grave e rouca, com um rugido grave por baixo.
- **Plana larga**: grave cheio e redondo, sem aspereza.
- **Plana de 4 faróis**: metálica, rouca no médio, cano que "canta".
- **Curta do Canter**: a mais aguda, leve e zunida.

**Para comparar com o som de antes:** rode o jogo com `-- --cab-sound=off` (ou me peça para desligar: um interruptor
nos dados). Na cena de teste do motor (`game/scenes/tools/engine_audio_test.tscn`, F6) a linha **Cabine** tem
"Nenhuma (antes)".

**Diga:** quais cabines ficaram boas, quais estão exageradas ou fracas demais (cada som é ajustado por números, sem
regravar), e se a **cara chata** pode ficar abafada ou deve voltar ao som de hoje (é a cabine de quem começa o jogo).

## T-496 · VIP completo (2026-11-24) — A CONFERIR (PC) + 2 confirmações

**No jogo que você joga nada mudou:** tudo está atrás do interruptor `vip`, desligado, e a cobrança de verdade
(`compra_real`) continua travada. Sem o interruptor não aparece nenhuma tecla nova (nem FOTO, nem VIP, nem o vale).

**Ver as fotos sem abrir o jogo:** `docs/capturas_t496/` (960x540 = PC, 2400x1080 = celular). Para refazer, no Git Bash na
pasta do projeto: `bash tools/capture_t496.sh`.

**Testar no PC** (perfil de teste, nunca o seu; a assinatura é a da **loja falsa**, sem cobrança):
`/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe --path game res://scenes/garage/garage.tscn -- --demo --shop=vip --eco=reparo_tempo`
1. **Tela do VIP:** na barra de baixo, toque **FOTO**. Sem VIP abre a tela do VIP (a linha do modo foto acesa em ciano),
   com os 9 benefícios, **R$ 14,99 por mês** e **ASSINAR** (só avisa que a cobrança ainda não existe). Toque **LIGAR VIP DE
   TESTE**: a assinatura fica **ATIVA ATÉ dd/mm** e todas as lâmpadas ficam verdes (o acelerar automático online foi feito na T-465).
2. **Visual do mês:** com o VIP ligado o botão neon vira **RECEBER VISUAL DO MÊS** (em novembro: o banco do interior). Depois
   vira **COMO CANCELAR**, que explica o cancelamento pelo Google Play.
3. **Modo foto:** feche a tela do VIP e toque **FOTO** de novo. A interface some; gire o caminhão com o dedo/mouse e toque
   **TIRAR FOTO**. Aparece o **cartão** (foto, seu nome, o caminhão, Destaque, Fama, selo VIP). **SALVAR** grava a foto em
   alta resolução e o cartão (a mensagem mostra a pasta); **COMPARTILHAR** abre o "salvar como" do Windows/Android.
4. **Oficina:** estrague peças numa corrida (ou use `--t496=repair`) e mande 3 para a oficina grátis em **REPARO**: duas
   consertam **ao mesmo tempo** (uma com "MEC. 2"). O botão **VALE VIP · TERMINAR AGORA** devolve na hora a peça comum ou
   incomum que mais demoraria; no mesmo dia ele fica desligado ("O vale de hoje já foi usado").
5. **Montagens:** MODELO > SALVOS mostra **x/15** com VIP (10 sem).
6. **Cancelar:** na tela do VIP toque **ENCERRAR TESTE**: tudo volta ao normal (1 mecânico, 10 montagens, FOTO abre a tela
   do VIP). O banco recebido continua seu e não pode ser vendido.
7. **Perfil:** `/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe --path game res://scenes/menu/main_menu.tscn -- --shop=vip --vip=on --screen=profile --profile-demo`:
   o **selo VIP** embaixo do nome e a tecla **VIP** no fim da coluna. Aba **NOME**: "VIP: 1 troca a cada 7 dias" (sem VIP,
   30 dias) e, com o preço ligado, "Esta troca custa 100 gemas".

Online (com o servidor) as mesmas ações vão para o servidor, que confere o VIP e os contadores na carteira dele. Offline,
na versão final, o vale, o visual do mês e a 2ª troca de nome em diante pedem para conectar.

**Confirme quando der:**
- **O VIP também paga os 100 gemas** na troca de nome (o VIP só não espera os 30 dias)? Foi o que eu adotei.
- **Visual do mês:** pus como proposta os 6 itens de interior que só se compram com gema (banco, volante, rádio, painel
  digital, console, painel híbrido), um por mês de nov/2026 a abr/2027. Quer outros itens (pinturas, rodas, adesivos)?
- "**Sem marca**" no modo foto: entendi como "sem marca d'água e sem a interface". Quem não é VIP não tem modo foto
  (a tecla abre a tela do VIP). Se preferir, dá para dar a foto comum (menor e com a marca do jogo) a todos.

Testes: `godot --headless --path game -s res://tests/run_tests.gd -- --only=vip_t496` (16).

## T-465 · acelerar automático (2026-11-24) — A CONFERIR (PC e celular)

**O que é:** uma opção nova em **Opções > Controles > Geral: Acelerar automático** (vem desligada). Ligada, o caminhão
acelera sozinho; você só **freia** e **troca de faixa**. Ao frear, o acelerador solta sozinho (como o piloto automático de
um carro); soltou o freio, ele volta ao fundo. Vale no toque, no teclado e no controle.
- **Campanha, fretes e corrida rápida:** grátis para todos.
- **Online:** só para VIP. Como o VIP ainda está desligado (interruptor `vip`), no online ele **não liga** e a largada
  avisa "ACELERAR AUTOMÁTICO: SÓ NO OFFLINE".

**Ver as fotos sem abrir o jogo:** `docs/capturas_t465/` (960x540 = PC, 2400x1080 = celular). Para refazer, no Git Bash na
pasta do projeto: `bash tools/capture_t465.sh`.

**Testar no PC:**
1. Abra o jogo, vá em **Opções > Controles**. No grupo **Geral**, embaixo da dificuldade dos chefes, ligue **Acelerar
   automático**. O texto embaixo explica onde vale.
2. Faça uma **corrida rápida**. Na largada aparece "ACELERAR AUTOMÁTICO · VOCÊ SÓ FREIA". No velocímetro, no canto de
   cima à esquerda, aparece a plaquinha verde **AUTO**. Solte o teclado: o caminhão acelera sozinho. Segure o freio (S ou
   seta para baixo): a plaquinha AUTO fica mais apagada e o caminhão freia de verdade; solte e ele volta a acelerar.
3. Pause a corrida, abra **Opções**, desligue e volte: o caminhão para de acelerar sozinho na hora.

**Testar no celular:** com a opção ligada, o pedal do acelerador aparece **apertado, com a placa AUTO**; tocar nele não
muda nada. Encostar no freio solta o acelerador.

**Como fica com o VIP (só teste, perfil de demonstração):**
`/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe --path game res://scenes/menu/main_menu.tscn -- --profile-demo --shop=vip --screen=options --options-tab=controls`
O texto da opção fica **âmbar**, "No online: só VIP", com a tecla **CONHECER O VIP** (abre a tela do VIP no item do
acelerar). Com `--vip=on` no fim do comando, o texto vira "no online também, porque você é VIP". Na tela do VIP, a
lâmpada do "Acelerar automático no online" agora acende igual às outras (antes era âmbar, "em breve").

**Medida com bots (pé no fundo perde tempo nas curvas?):** **não perde tempo**. Nos duelos da Campanha (3 rotas, 6 corridas cada, o computador dirigindo), segurar o acelerador no fundo e **nunca frear** chegou em média **25 s antes** e venceu 17 de 18 (dirigindo com cuidado: 8 de 18). O preço é a **carga**: sobraram só 9–19% (com cuidado, 57–90%) e houve o dobro de batidas, ou seja, frete mal pago e mais conserto. O automático freando nas horas certas ficou igual a dirigir no manual. Como qualquer um pode segurar o pedal com o dedo, o automático no online **não dá vantagem** a quem é VIP: é só conforto. Se você quiser que as curvas custem **tempo** (e não só carga), é outra tarefa de equilíbrio, que muda o jogo para todo mundo: me diga.

Testes: `godot --headless --path game -s res://tests/run_tests.gd -- --only=auto_throttle_t465` (12).

## T-494 · prédio da LOJA no pátio do menu (2026-11-24) — A CONFERIR (PC) + 3 confirmações

**O que é:** a Loja virou um **estabelecimento do lado de fora**, como você pediu: um prédio no pátio do menu, à esquerda,
logo depois da loja de conveniência. Tem letreiro neon **LOJA**, portas de vidro, lanternas vermelhas (o tema do Passe 1),
uma gema azul girando no telhado e, pela vitrine, os expositores de gema, o balcão VIP e os cartazes dos kits. As peças
de ¥ continuam na garagem.

**Ver as fotos sem abrir o jogo:** `docs/capturas_t494/` (`pc_960x540_*` = PC, `celular_2400x1080_*` = celular). Para
refazer, no Git Bash na pasta do projeto: `bash tools/capture_t494.sh`.

**Testar no PC (como o jogo está hoje, beta):**
1. Abra o jogo. Na coluna de faixas, a última grande agora é **LOJA** (com "em breve" do lado).
2. Passe o mouse (ou desça com a seta) até **LOJA**: a câmera vai até o prédio e as **portas de vidro se abrem**. Na
   porta há uma plaquinha **EM BREVE**.
3. Clique em **LOJA** (ou toque no prédio): aparece a caixa "A loja chega em breve. Nesta versão nada é vendido." com OK.
   OK volta para o menu com a faixa LOJA escolhida.

**Testar a Loja por dentro (só teste, perfil de demonstração, nada é cobrado):**
`/d/DEV/Godot/Godot_v4.7.2-stable_win64.exe --path game res://scenes/menu/main_menu.tscn -- --profile-demo --shop=all --screen=shop`
- Abas no topo: **GEMAS · VIP · KITS DOS CHEFES · PASSE · EXTRAS**. Dinheiro e gemas nas plaquinhas de madeira em cima.
- **GEMAS:** 5 pacotes em folhas de papel com o preço em R$ (o de R$ 250 fica escondido até existir a tela de idade).
  COMPRAR mostra a confirmação (preço, "Conteúdo fixo. Nada sorteado.", foco no CANCELAR); PAGAR faz uma **compra de
  TESTE** (loja falsa, sem cobrança) e as gemas aparecem no saldo.
- **VIP:** os benefícios e o preço; o neon **VER O VIP** abre a tela do VIP da T-496.
- **KITS DOS CHEFES:** os 9 kits com o motivo de ainda não venderem (vença o chefe / peças em criação / ajuste das peças).
- **PASSE:** temporada 1 "Festival das Lanternas", 50 níveis, 8 semanas; o neon **PREMIUM · R$ 49,99** faz a compra de teste.
- **EXTRAS:** vagas de caminhão (**VER VAGAS NA GARAGEM** abre MODELO > VAGAS), itens só de gema e cabine americana
  ("em breve"), **histórico de compras** e **RESTAURAR COMPRAS** (explica que precisa do Google Play).
- **PEÇAS NA GARAGEM** (embaixo) leva para a garagem. **VOLTAR** (ou Esc) fecha a Loja.

**Peso e velocidade:** nenhum modelo nem textura nova (APK com menos de 0,05 MB a mais). No PC simulando o celular o menu
não ficou mais lento, e a câmera parada na Loja é o lugar mais leve do menu (`docs/capturas_t494/medidas.txt`). Falta
medir no celular: no APK de teste, Opções > Avançado > Medidor de desempenho, abrir o menu e parar na faixa LOJA.

**Confirme (eu escolhi, troca rápido):**
1. **Lugar do prédio:** à esquerda do pátio, depois da loja de conveniência. Prefere outro lugar?
2. **Faixa LOJA no fim da coluna grande** (depois de Corrida rápida). Prefere logo depois de Garagem?
3. **EXTRAS:** vagas, itens só de gema, cabine americana e histórico. Tira ou põe alguma coisa?

Testes: `godot --headless --path game -s res://tests/run_tests.gd -- --only=shop_t494` (11).

## T-505 · som do motor RECRIADO para cada cabine (2026-11-25) — virou a T-506 (sons para comprar; confira lá)

Agora é o que você pediu: o som do motor padrão foi **recriado no ElevenLabs para cada cabine** (gravações próprias, afinadas
pelo giro como o som padrão). A cara chata continua com o som padrão. Custo: 1.980 créditos; a reserva das vozes dos chefes
está intacta. O APK cresce cerca de 1,8 MB.

**Ouvir sem abrir o jogo:** na pasta `docs/audio_t505/`, toque primeiro `cab_chata.wav` (o som padrão) e depois os outros
`cab_*.wav`, um por cabine (26 s cada: lenta, pé no fundo trocando marchas, solta, freia). Para comparar com o ajuste antigo
(T-501), os arquivos de mesmo nome estão em `docs/audio_t501/`. O que cada uma deveria parecer: `docs/audio_t505/README.md`.

**Ouvir no jogo (PC ou celular):**
1. Garagem > MODELO > **Cabine** > toque numa cabine: na ficha, aperte **OUVIR**.
2. Troque a cabine do caminhão principal e faça uma corrida: o som é o da cabine dele.
3. No PC os rivais também tocam o som da cabine que mostram (no celular, ainda o ajuste antigo, mais leve).

**Atenção:** o som recriado vale com o **motor padrão** (e o leve do Canter). Se você comprou o **6 cil. preparado** ou o **V8**,
ouve o som desse motor (com o ajuste antigo da cabine por cima). E vale com Opções > Áudio > Som do motor no padrão
("Novo (ElevenLabs afinado)").

**Diga:** (1) quais cabines ficaram boas e quais refazer (cada refação de uma cabine custa ~260 créditos; ajustar o tom sem
gerar de novo é grátis); (2) se a curta e a plana de 4 faróis ficaram com o caráter certo (as medidas dizem que saíram mais
escuras do que o nome sugere); (3) se quer o som da cabine também com o 6 cil. preparado e o V8 (mais ~3.000 créditos).

## T-506 · sons de motor para COMPRAR, todo caminhão com o som padrão (2026-11-25) — APROVADO pelo Marco (2026-11-27: `cab_curta` fora, os outros 5 à venda)

Como você pediu: **todos os caminhões tocam o som padrão** (trocar de cabine não muda mais o som). Os sons recriados viraram
**5 sons novos para comprar**, e cada caminhão usa o que você escolher. A **curta não entrou** (os arquivos ficaram guardados,
só não tocam e não vão no APK).

| Na loja | Era a cabine | Como soa |
| --- | --- | --- |
| **Trovão V8** | americana | o mais grave, rouco, rugindo |
| **Seda Turbo** | japonesa alta | fino, limpo e rápido, o mais brilhante |
| **Estradeiro** | plana larga | redondo e cheio, sem aspereza |
| **Cano Cantor** | plana de 4 faróis | metálico e rouco no médio, cano que canta |
| **Marimbondo** | Canter | leve e zunido |

**Como testar (PC ou celular):**
1. Garagem > **MECÂNICA** > **SOM** (o alto-falante, entre Extras e Buzina). A lista tem **Padrão** (em uso) e os 5 sons.
2. Toque num som: a ficha mostra como ele soa e o preço. Aperte **OUVIR** para ouvir o motor do seu caminhão com aquele som
   (não precisa comprar para ouvir).
3. Aperte **COMPRAR**: o dinheiro sai e o som já fica **EM USO** neste caminhão. Toque em **Padrão** > **USAR ESTE SOM** para
   voltar; o som comprado continua seu (aparece **POSSUI**).
4. Faça uma corrida: o seu caminhão toca o som escolhido. Troque a cabine na garagem e veja que o som **não muda**.
5. Se usa vagas de caminhão: cada caminhão escolhe o seu som (comprou uma vez, vale para todos).
6. Prints prontos: `docs/capturas_t506/` (960x540 e 2400x1080, pt e en).

**Bom saber:** o som comprado toca com **qualquer motor** (até o V8 pode ter o Marimbondo); a força continua a do motor
comprado. Ele vale no modo padrão de Opções > Áudio > Som do motor ("Novo (ElevenLabs afinado)").

**Diga (PRECISA DECISÃO):** o **preço**. Proposta: **30.000 ¥** cada hoje (240.000 ¥ quando a curva de preços nova ligar), ou
**250 gemas** quando a loja de gemas abrir (mesmo preço das peças raras). Outra opção: só por gemas (100–200), mas aí hoje
ninguém conseguiria comprar e quem não tem gema nunca teria. E diga se algum nome não ficou bom.
- T-508: editor de rivais e Fases cabem em 960x540 e no celular largo; conferir abrindo o Modo Criador numa janela 16:9; capturas em docs/capturas_t508/

## T-509 · cor das peças: a grade só mostra cores que mudam a peça (2026-11-26) — APROVADO pelo Marco (2026-11-27, como ficou)

Você tinha razão: em muitas peças a cor "não mudava nada". A pintura funcionava, mas a grade oferecia **18 cores em toda
peça**, e várias só mudam partes que aquela peça não tem. Exemplos: o para-lama cromado com nervuras só tem "painel", e o
painel é preto em 13 das 18 cores; as 4 cores pretas (com ciano, rosa, verde, vermelho) só diferem na luz, então numa peça
sem luz eram iguais (a preto/vermelho custava 8.000 ¥ e ficava igual à preto/ciano); os frisos cromados não têm nada
pintável; e alguns foguetes, lábios e faróis mostravam "cor do neon" sem ter neon.

Agora a grade de cada peça só mostra cores que deixam a peça diferente, e a amostra mostra a cor que vai aparecer.

**Como testar (PC ou celular):**
1. Garagem > DECORAÇÃO > LATERAL > **Para-lamas** > instale o **Para-lama cromado com nervuras**. Desça a ficha: a grade
   tem **5 cores** (antes 18). Toque em cada uma: todas mudam o para-lama.
2. TETO > **Viseira** > **Viseira cromada de lâminas** (sem luz): **13 cores**, só uma preta. Antes eram 18 com 4 pretas iguais.
3. FRENTE > **Frisos frontais**: no lugar da grade aparece "Cor fixa: esta peça não troca de cor" (e não aparece mais
   "Modo das luzes", que ela não tem).
4. Uma viseira ou deque com neon/LED continua com as 18 (ou 17) cores, e a grade da luz continua lá.
5. Se você já tinha pago uma cor que agora é igual a outra, ela continua sua e aparece marcada.
6. Prints antes/depois: `docs/capturas_t509/antes` e `docs/capturas_t509/depois`. Tabela de todas as peças:
   `docs/AUDITORIA_COR_T509.md`.

**Diga (PRECISA DECISÃO), nada disso trava o jogo:**
1. **Peças só com painel** (para-lama cromado com nervuras, placas com moldura cromada, lábio do para-choque...): ficam com
   5 cores (A) ou o painel passa a pegar a cor principal e ganha as 13 (B, mas o visual de fábrica de algumas muda: o
   painel preto vira cromo/dourado).
2. **Frisos frontais, frisos triplos e trilhos cromados**: ficam só cromo (A) ou viram pintáveis com cromo de fábrica (B,
   sem Blender).
3. **3 peças da Meshy sem nada pintável** (para-choque bull-bar, para-choque do samurai, traseiro das escamas): ficam com
   cor fixa (A) ou fazemos máscara de pintura no Blender (B, trabalho de arte).
4. **Luzes âmbar fixas** (chaminé J âmbar, buzina de navio, leque âmbar, barra dourada, bull-bar): continuam âmbar (A) ou
   viram LED com cor escolhível (B).

## T-510 · frisos e trilhos cromados agora aceitam cor (2026-11-26) — A CONFERIR (PC e celular)

Suas decisões da T-509 aplicadas: só-painel continua com 5 cores, as 3 da Meshy com cor fixa, âmbar continua âmbar e
**Frisos frontais, Frisos cromados triplos e Trilhos cromados agora trocam de cor** (13 cores). De fábrica continuam
cromados, iguais a antes.

**Como testar:**
1. Garagem > DECORAÇÃO > FRENTE > **Frisos frontais** (ou **Frisos cromados triplos**): a ficha mostra a grade com 13 cores
   (antes "Cor fixa"). Escolha preto/vermelho, rosa/branco ou dourado: as linhas acima da grade mudam de cor. Cromo/ciano
   volta ao cromo.
2. LATERAL > Saias laterais > **Trilhos cromados**: a mesma coisa nos trilhos e postes da saia.
3. Se você já tinha posto outra cor nessas peças antes (ela não fazia nada), elas continuam cromadas e o valor pago voltou.
4. Prints: `docs/capturas_t509/depois/folha_t510_frisos.png`, `folha_t510_frisos_triplos.png`, `folha_t510_trilhos.png`
   (em cima antes, embaixo depois).

## T-514 · visão de dentro da cabine no celular (2026-11-26) — A CONFERIR (celular)

Antes, no celular, a visão de dentro só ligava **segurando** o botão da câmera (ninguém descobre) ou pela opção "Começar a
corrida dentro da cabine". Agora há um **botão com um volante**, logo acima do botão da câmera.

**Como testar no celular:**
1. Comece qualquer corrida (Campanha, frete, corrida rápida ou online). À direita, acima do botão da câmera, aparece o botão
   redondo com o volante.
2. Toque nele uma vez: a câmera vai para dentro da cabine, o botão fica **dourado** e aparece "VISÃO DE DENTRO" no alto.
   Os pedais, as setas e os outros botões continuam no mesmo lugar e funcionando (dá para tocar com o acelerador apertado).
3. Toque de novo (ou toque na câmera): volta para fora e o botão apaga. A próxima corrida começa onde você parou.
4. Se o botão atrapalhar: Opções > Controles > Toque > desligue "Botão da visão de dentro" (segurar a câmera continua valendo).
5. Canhoto (Opções > Controles > Canhoto): o botão vai junto para o lado esquerdo, acima da câmera.
6. Prints: `docs/capturas_t514/` (20x9 = 2400x1080, 16x9 = 960x540; dentro/fora, dia/noite, Baixa, canhoto).

**Diga se quiser outro lugar para o botão** (hoje: acima da câmera). Outras opções: virar mais uma câmera no botão da câmera,
ou ficar no alto, ao lado da pausa.

## T-513 · músicas dos fretes: 10 rotas de frete (2026-11-26) — decisões respondidas (2026-11-27), confira na T-518

Cada frete agora tem a sua rota e a sua música; a pista dura a música + 2 s.

| Rota | Nome (kanji só no dado) | Música (título original) | Música | Rota (+2 s) | Trecho | Hora/clima | Trânsito | km | Erro do bot |
|---|---|---|---|---|---|---|---|---|---|
| r01 | Praia de Chigasaki · 茅ヶ崎海岸 | 夢桜 — Yumezakura | 3:52 | 3:54 | Costa | Noite | leve | 6,26 | -0,03 s |
| r02 | Porto de Odawara · 小田原港 | 涙の港 — Namida no Minato | 3:50 | 3:52 | Costa | Noite | normal | 5,59 | +0,27 s |
| r03 | Cabo de Manazuru · 真鶴岬 | 最後の灯 — Saigo no Akari | 4:04 | 4:06 | Costa | Noite com chuva | leve | 6,52 | -0,20 s |
| r04 | Noite de Atami · 熱海 | 男の背中 — Otoko no Senaka | 4:02 | 4:04 | Costa | Noite | pesado | 5,93 | -0,40 s |
| r05 | Baía de Tóquio · 東京湾 | 明日へ咲く花 — Ashita e Saku Hana | 3:58 | 4:00 | Viaduto | Dia | normal | 5,65 | -0,07 s |
| r06 | Anel do Shutokō · 首都高環状線 | 突き抜けろ (Tsukinukero) | 3:49 | 3:51 | Viaduto | Dia | pesado | 5,19 | +0,13 s |
| r07 | Pontes de Shinagawa · 品川 | 青春の残響 (Seishun no Zankyō) | 3:49 | 3:51 | Viaduto | Entardecer com chuva | normal | 5,44 | -0,10 s |
| r08 | Lagos do Fuji · 富士五湖 | 風の行方 — Kaze no Yukue | 4:59 | 5:01 | Montanha | Dia | leve | 6,74 | -0,29 s |
| r09 | Estrada de Fujinomiya · 富士宮 | 蒼炎 — Sōen | 4:32 | 4:34 | Montanha | Dia | normal | 6,12 | +0,03 s |
| r10 | Subida de Gotemba · 御殿場 | 鬼神の宴 — Kishin no Utage | 4:03 | 4:05 | Montanha | Dia | pesado | 5,24 | -0,22 s |

Como testar:
1. Menu > **Fretes**. Cada etiqueta mostra, na 3ª linha, o **nome da rota e a hora/clima** (ex.: "Porto de Odawara · Noite").
2. Escolha uma etiqueta: na folha da direita aparecem o nome da rota, a **placa de aço com a duração** (ex.: 3:52), a linha
   "Noite · trânsito normal · 5,6 km" e a tecla **▶**. Toque no ▶: tocam 10 s da música (a música do menu abaixa e volta).
   Toque de novo para parar.
3. ACEITAR e correr: a música da rota começa no **verde** e acompanha a corrida. Se acabar antes de chegar, fica só o som da
   estrada (sem repetir). Chegando antes, a música desce suave para a tela de resultado.
4. Depois de entregar, o quadro novo **não traz de novo a rota que você acabou de fazer**, e os contratos de um mesmo trecho
   vêm em rotas diferentes.
5. PC: Modo Criador > Fases > **Rotas de frete**: as 10 rotas, Ouvir, trecho, hora/clima, trânsito e avisos. Mudou trecho ou
   trânsito? Aparece o aviso para recalibrar (`bash tools/recalibrar_tudo.sh`).
6. Prints: `docs/capturas_t513/` (PC 1920x1080 e celular 2400x1080; editor 960x540).

**Decisões (respondidas pelo Marco em 2026-11-27, aplicadas na T-518):** nomes aprovados; amanhecer liberado; escolha
livre da rota no lugar do sorteio; músicas do Marco (Suno pago, T-515). A tabela acima é a de antes da T-518 (hora/clima
de r01, r05, r08 e r10 mudou: veja a T-518). Texto original:
- **Nomes** das 10 rotas (tabela acima; evitei "Shōnan" e "Hakone", que já são nomes de fases). Troque à vontade em
  `tools/gen_t513_fretes.py` (ou me diga os nomes).
- **Variedade**: os chefes já ocupam quase todas as combinações trecho + hora/clima; sem chuva só sobram costa à noite,
  viaduto de dia e montanha de dia. Usei o **trânsito** (leve/normal/pesado) para as rotas não se repetirem. Quer mais
  variedade? (A) liberar o **amanhecer** (já pronto, nunca usado) em algumas rotas; (B) aceitar repetir a hora/clima de um
  chefe (a música e o comprimento já são outros); (C) deixar como está.
- **Sorteio x escolha livre**: hoje a rota de cada contrato é sorteada. Prefere escolher a rota/música livremente?
- **Origem das músicas** dos fretes (Suno, plano pago?): `docs/LICENCAS.md` está como "a confirmar".
- Os `.mp3` originais saíram de `game/` e estão em `docs/Fretes/` (cópia conferida): o APK leva só os `.ogg`.

## T-518 · fretes com ESCOLHA LIVRE da rota + amanhecer + chefe 1 para perfil novo (2026-11-27) — A CONFERIR (PC e celular)

O que mudou:
- **Você escolhe a rota.** Menu > **Fretes**: a placa da esquerda agora lista as **10 rotas** por trecho (Trecho 1 costa,
  Trecho 2 viaduto, Trecho 3 montanha). Cada rota mostra: o ícone do céu (sol, lua, amanhecer, chuva), nome, hora/clima,
  trânsito, km, a placa com a duração (m:ss) e a tecla ▶ (10 s da música).
- **Rota já feita** ganha o carimbo vermelho **FEITA ×N** (N = quantas vezes você terminou um frete nela) e, se você
  entregou, o **melhor tempo** embaixo ("Melhor 3:56"). No alto: "3/10 feitas".
- Tocar numa rota abre **embaixo dela as cargas** do trecho ("CARGAS PARA ESTA ROTA": as mesmas 2 etiquetas de antes, agora
  com a rota escolhida). Tocar numa carga mostra a folha à direita; **ACEITAR** corre essa carga nessa rota (música, hora/clima,
  trânsito e prazo da rota). As cargas, os valores, o baú/graneleira e o peso não mudaram.
- Ao abrir o Mercado, já vem aberta a **primeira rota que você ainda não fez** (a lista rola até ela).
- Rotas de trecho ainda bloqueado ficam em **vidro escuro**: não abrem, mas a ▶ toca (para ouvir antes).
- **Amanhecer** liberado: r01 Praia de Chigasaki, r05 Baía de Tóquio e r08 Lagos do Fuji são de amanhecer; r10 Subida de
  Gotemba virou dia com chuva. Só r02 e r04 continuam iguais entre si (costa à noite, trânsito normal × pesado): a costa só tem
  3 combinações livres dos chefes para 4 rotas, e "Noite de Atami" pede a noite. A duração das pistas não mudou.
- **Daigo Tanaka (chefe 1)**: Fama/Destaque mínimos **0/0** (antes 60/140): perfil novo corre a fase 1 da Campanha.
- No PC, Modo Criador > Fases > **Rotas de frete**: o menu de hora/clima tem "Amanhecer".

Como testar (PC e celular):
1. Menu > **Fretes**. Veja a lista das rotas; role com o dedo. Toque na ▶ de uma rota qualquer: tocam 10 s da música dela
   (a tecla fica acesa). Toque em outra rota: a prévia para.
2. Toque numa rota (ex.: Lagos do Fuji, se o Trecho 3 estiver liberado): as cargas aparecem embaixo dela e a folha mostra
   "Lagos do Fuji · Amanhecer". ACEITAR e correr: céu de amanhecer (laranja) e a música da rota.
3. Volte ao Mercado depois de entregar: a rota ganhou **FEITA ×1** e o melhor tempo; a contagem subiu ("1/10 feitas").
4. Perdeu (prazo ou rival)? Conta como "FEITA" (você correu a rota), mas sem melhor tempo. Desistir pela pausa não conta.
5. Campanha num perfil novo: o Daigo aceita o desafio da fase 1.
6. Prints: `docs/capturas_t518/` (PC 1920x1080 e celular 2400x1080: com rotas feitas, montanha aberta, perfil novo, inglês;
   editor 960x540; uma corrida de amanhecer).

Seu save: as rotas que você já entregou depois da T-513 (as últimas 10 entregas) já aparecem como FEITA ao abrir (contagem a
partir do histórico; sem melhor tempo, porque o histórico não guardava o tempo). Nada mais muda no save.

## T-521 · tela de título com a imagem escolhida, em TODA abertura (2026-11-27) — A CONFERIR (PC e celular)

O que mudou: toda vez que o jogo abre aparece a imagem do caminhão com o logo CHROME DYNASTY e o botão neon
**ENTRAR** (no celular: **TOQUE PARA JOGAR**). Um toque/clique em qualquer lugar entra. Embaixo à esquerda: como você
está jogando ("Jogando como convidado" ou "Conta Google: seu nome") e a versão. Fotos: `docs/capturas_t521/`.

- [ ] PC: abra o jogo. Aparece a tela de título (não o menu direto). Clique em ENTRAR (ou aperte Enter): o menu aparece na hora.
- [ ] PC: abra de novo e clique em qualquer lugar da imagem: entra também. Vá a uma corrida e volte ao menu: o título NÃO aparece de novo.
- [ ] Celular: abra o app. A imagem enche a tela sem esticar, o caminhão e o logo inteiros, o botão no canto de baixo à
      direita longe do entalhe/barra de gestos. Toque em qualquer lugar: entra.
- [ ] Já entrou com Google antes? Embaixo aparece "Conta Google: <seu nome>" e ENTRAR entra direto, sem pedir o Google.
      (Se a sessão for antiga, pode aparecer o nome do piloto em vez do nome do Google até o próximo login: normal.)
- [ ] Convidado: aparece "Jogando como convidado" e a tecla "Ligar ao Google" (opcional; ENTRAR funciona sem ela).
- [ ] Sem internet (modo avião): o título abre e ENTRAR entra igual.
- [ ] Opções > Controles > Idioma = English: o título mostra START / TAP TO PLAY e "Playing as a guest".
- Pergunta: a imagem tem placas em japonês (スピード, 伝説) pintadas no cenário. Pela regra da T-309 isso é "mundo" (placa
  neon), então ficou. Se preferir uma versão sem elas, gere/peça uma variante da imagem.

## T-583 · estrada dentro da água (2026-12-02) — A CONFERIR

Fase 3 da demo (Takeshi), do meio para o fim: a estrada não fica mais debaixo do mar. Teste: jogar a fase e conferir que há asfalto o tempo todo, com o mar só à direita.

## T-586 · interface maior no celular (2026-12-02) — A CONFERIR (celular)

1. Gere o AAB com `-VersionCode 3`, envie ao teste fechado e atualize pela Play, sem desinstalar.
2. Menu, Opções, Diário e garagem ~30% maiores. Opções, Diário e Sair com letra maior.
3. Garagem > DECORAÇÃO: as subabas ficam em 2 linhas, 1 linha inteira de cartões, e dá para rolar mais.
4. Opções > Gráficos > "Tamanho da interface" mostra "Automático (130%)" ou "(135%)". Dá para testar 100%, 115% e 130%.
5. A corrida fica igual.
6. No PC nada muda.
