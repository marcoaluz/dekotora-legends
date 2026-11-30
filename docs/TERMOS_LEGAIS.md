# Termos legais do jogo: lista, rascunhos e tela de idade (T-488, 2026-11-19) — PROPOSTA

**T-535 (2026-11-30):** as minutas para o advogado agora estão em `docs/legal/` (viram as páginas do site com
`python tools/build_legal_pages.py`; lista do advogado em `docs/legal/CHECKLIST_ADVOGADO.md`). Os rascunhos da seção 4
abaixo ficam só como histórico; as seções 1 a 3 (leis, Play e idade) continuam valendo.

Status: **rascunho para o Marco e para o advogado.** Nada disto está no jogo. Eu não sou advogado: este documento junta o
que a lei e o Google Play pedem (lido nas fontes oficiais em 2026-11-19, lista na seção 8) e propõe textos e telas.
**Antes de publicar com compras, um advogado precisa revisar tudo que está marcado [ADVOGADO].**
**T-491 (2026-11-23):** o Marco aprovou as regras de menores recomendadas (seção 2.1 e 3) e decidiu falar com o advogado
**antes de ligar qualquer compra** (seção 6).

Marcas usadas:
- **[CONFIRMADO]** li na fonte oficial nesta data (lei no Planalto/Câmara, página do Google).
- **[FONTE SECUNDÁRIA]** só achei em escritório de advocacia, blog ou notícia.
- **[A CONFERIR]** sei de memória ou é regra que muda; precisa olhar a página atual.
- **[ADVOGADO]** decisão jurídica; não dá para resolver só com leitura.

Ligações: `docs/LOJA_PROPOSTA.md` (loja, gemas, Passe, VIP), `docs/CONTA_LOJA.md` (conta e compra), `docs/POLITICA_PRIVACIDADE.md`
(rascunho antigo, de antes das contas: precisa ser trocado pelo da seção 4.2), `docs/LOJA.md` (ficha da loja),
`docs/LOJA_LACUNAS_E_DEMO.md` (o que falta fazer e o mínimo para a demo).

---

## Resumo em 10 linhas

1. O jogo precisa de **11 documentos ou telas legais** (tabela da seção 1). Hoje existe só um rascunho de política de
   privacidade, que está **desatualizado** (diz "sem cadastro" e "sem compras").
2. **ECA Digital (Lei 15.211/2025) está em vigor desde 17/03/2026**; quem fiscaliza é a ANPD; a fiscalização com foco em
   aferição de idade começa em **janeiro de 2027**. [CONFIRMADO]
3. A lei **proíbe caixa de recompensa** (loot box) em jogo de provável acesso por menores (art. 20). Nós não temos nenhuma. [CONFIRMADO]
4. A lei **proíbe autodeclaração de idade** para conteúdo impróprio a menores de 18 (art. 9º). Nosso jogo é 13+, então a
   data de nascimento digitada **talvez não baste sozinha** para o resto. [ADVOGADO]
5. Por isso a tela de idade proposta usa **primeiro o sinal de idade do Google Play** (Play Age Signals API, que já
   responde no Brasil) e a data digitada só quando não houver sinal (PC, sinal não compartilhado). [CONFIRMADO: a API existe]
6. Para 13–17 anos: **termo de autorização do responsável**, **compras desligadas por padrão** (art. 18, II: o responsável
   pode restringir compras) e **Painel do responsável** com PIN (compras, online, tempo de jogo).
7. Menores de 13: o jogo é 13+ (decisão do Marco, T-456): a proposta **bloqueia** com uma tela neutra. [ADVOGADO]
8. Google Play exige: política de privacidade com link, formulário de **Segurança dos dados**, **exclusão de conta no app e
   por link na web**, classificação etária (IARC), público-alvo, cobrança do Play para tudo que é digital. [CONFIRMADO]
9. **Achado:** o login com Google pelo Supabase guarda o **e-mail** da conta Google (tabela `auth.users`); a política e o
   formulário do Play precisam dizer isso. E o tráfego do jogo online (ENet) **não é criptografado** hoje. [A CONFERIR]
10. **Achado:** o chefe com **cigarro aceso** (T-316) entra no questionário de classificação etária ("tabaco").

---

## 1. Lista de tudo que é necessário

"Demo" = mínimo para publicar a demo **sem** compras de dinheiro real (ver `docs/LOJA_LACUNAS_E_DEMO.md`).
"Venda" = antes de ligar qualquer compra.

| # | Documento ou tela | Para quê | Quem exige | Quando | Onde fica | Advogado? |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | **Termos de Uso** | regras do jogo, conta, conduta, itens virtuais, suspensão, contato | boa prática; base para suspender trapaça e para a relação de consumo | Demo | página web + link no jogo (Boas-vindas, Opções > Sobre) | **sim** |
| 2 | **Política de Privacidade (LGPD)** | que dados, para quê, com quem, por quanto tempo, direitos | LGPD; **Google Play exige link** na ficha e dentro do app | Demo | página web pública + link no jogo | **sim** |
| 3 | **Tela de idade** (sinal do Google ou mês/ano de nascimento) | saber se é menor de 13, 13–17 ou 18+ | ECA Digital arts. 9º–15 (aferição de idade); Play (público-alvo) | Demo | no jogo, antes do cadastro | **sim** (se a data digitada basta) |
| 4 | **Termo de autorização do responsável** (13–17) | consentimento do responsável e regras padrão para menor | ECA Digital arts. 17, 18, 21, 24; Lei 14.852 arts. 16–17; LGPD art. 14 | Demo (se o online estiver ligado para menores) / Venda | no jogo | **sim** |
| 5 | **Painel do responsável** (PIN) | ligar/desligar compras e online, limite de gasto, tempo de jogo | ECA Digital art. 18 (I a VI) | Venda (parte "tempo de jogo" e "online": Demo) | no jogo, Opções > Conta | sim (o que basta) |
| 6 | **Política de compras, reembolso e arrependimento** | como compra, preço, pendente, estorno, 7 dias (CDC) | CDC art. 49; Decreto 7.962/2013; Play (preço claro) | Venda | página web + resumo na confirmação de compra | **sim** |
| 7 | **Política de gemas** (moeda virtual) | gema não é dinheiro, não vira ¥, não transfere; grátis × pagas; estorno revoga | Play (moeda virtual só no jogo); CDC (informação clara) | Venda | página web + "?" na aba GEMAS | sim |
| 8 | **Regras do Passe da temporada** | XP, teto, prêmios fixos, nada se perde, níveis de bônus | CDC (informação clara); Play (sem enganar) | Venda (o Passe grátis pode ir antes) | tela do Passe ("REGRAS") + página web | não (revisar junto) |
| 9 | **Termos da assinatura VIP** | preço, renovação automática, como cancelar, o que perde | **Política de assinaturas do Play**; CDC | Venda (só quando existir VIP) | aba VIP + página web | sim |
| 10 | **Exclusão de conta e de dados** | apagar a conta e os dados (7 dias, decidido T-443) | **Google Play (no app e por link na web)**; LGPD art. 18 | Demo (o jogo já cria conta) | Opções > Conta > Excluir conta + página web | não |
| 11 | **Aviso "sem compra aleatória"** | declarar que nada é sorteado | ECA Digital art. 20; Play (se tivesse, teria de mostrar as chances) | Venda | texto fixo na loja e nos termos; resposta no questionário IARC | não |
| extra | Aviso de saúde (luzes que piscam) | raios, neon e clarões; a opção "Reduzir clarões" já existe | boa prática (não achei lei) | Demo | 1ª abertura (uma vez) + Opções | não |
| extra | Créditos e licenças de terceiros | fontes OFL, sons CC0, mapa Natural Earth, modelos | licenças (a OFL pede o aviso junto da fonte) | Demo | Opções > Sobre > Créditos | não |
| extra | Canal de denúncia e suporte | denunciar nome ofensivo, pedir ajuda, recorrer de suspensão | Lei 14.852 art. 16 (jogo com interação de provável acesso por menores); Decreto 7.962 (atendimento) | Demo | e-mail + botão "Denunciar" no nome do jogador | sim |

### 1.1 Exigências do Google Play (Play Console > Conteúdo do app)

| Item no Console | O que responder ou fazer | Estado hoje | Fonte |
| --- | --- | --- | --- |
| **Política de privacidade** (URL) | página pública com a política da seção 4.2 | rascunho antigo e errado | [CONFIRMADO] Play exige |
| **Acesso ao app** | login é opcional (convidado): dizer que não precisa de credencial | — | [A CONFERIR] |
| **Anúncios** | "não contém anúncios" (até existir anúncio) | certo hoje | [A CONFERIR] |
| **Classificação do conteúdo** (questionário IARC; no Brasil vira a classificação indicativa) | violência de batida de carro (sem sangue), **tabaco** (chefe com cigarro aceso, T-316), linguagem das falas (conferir xingamentos nas vozes), **usuários interagem** (online com amigos, nomes visíveis), **compras digitais** (sim, quando a loja ligar), **itens aleatórios: não** | não preenchido | [A CONFERIR] o resultado (provável 10 ou 12 anos) |
| **Público-alvo e conteúdo** | faixas **13–15, 16–17, 18+** (fora do programa Famílias, que é para menores de 13) | decisão T-456: 13+ | [A CONFERIR] |
| **Segurança dos dados** | tabela da seção 1.2 | não preenchido | [CONFIRMADO] obrigatório, inclui a pergunta de exclusão de conta |
| **Exclusão de conta** | link da página web + caminho no app | não existe no jogo | [CONFIRMADO] |
| **Recursos financeiros / governo / saúde / notícias** | não se aplica | — | — |
| **Sinais de idade** (página "Age signals" do Console) | opcional: faixas próprias (até 3 idades mínimas, 2 anos de distância, troca 1 vez por ano). As padrão (0–12, 13–15, 16–17, 18+) já servem | — | [CONFIRMADO] |
| **Perfil de pagamentos** | necessário para vender; dados fiscais | não criado | [A CONFERIR] se a conta pessoal que vende tem o **endereço exibido** na ficha |
| **Teste fechado** | conta pessoal criada depois de 13/11/2023: **12 testadores por 14 dias seguidos** antes de pedir produção | não feito | [CONFIRMADO] |
| **Política de pagamentos** | tudo que é digital pelo Google Play Billing; preço no jogo igual ao da janela do Google; moeda virtual só neste jogo; não mandar para pagamento de fora | planejado | [CONFIRMADO] |
| **Biblioteca de cobrança** | versão 8 ou mais nova para apps novos e atualizações desde 2026 | — | [A CONFERIR] (fonte em `CONTA_LOJA.md`) |

### 1.2 Formulário "Segurança dos dados" (rascunho das respostas)

| Dado | Coleta? | Para quê | Compartilhado? | Observação |
| --- | --- | --- | --- | --- |
| Identificador da conta (id do Supabase; "sub" do Google) | sim | conta, salvar progresso, compras | não (o Supabase e o Google são operadores) | |
| **E-mail** | **sim, se entrar com Google** | login | não | **Achado:** o Supabase Auth guarda o e-mail da identidade Google em `auth.users`, mesmo que as nossas tabelas não guardem. [A CONFERIR no painel] |
| Nome exibido, #número, código de amigo | sim | aparecer para os amigos no online | visível para outros jogadores | |
| Foto do perfil | **não** (a foto própria fica só no aparelho; online vai só o id da galeria, T-485) | — | — | |
| Progresso do jogo (save) | sim | salvar e jogar em outro aparelho | não | |
| Histórico de compras | sim (quando a loja ligar) | liberar itens, estorno, fraude | não | |
| Faixa de idade e registro da autorização | sim (proposta da seção 2) | cumprir ECA Digital | não | guardar só mês/ano e a faixa |
| Endereço IP, registros técnicos | sim | conectar ao servidor, segurança | não | dizer por quanto tempo ficam os registros |
| Diagnóstico/falhas | não (o jogo não envia relatório de falha) | — | — | conferir se algum plugin envia |
| Localização, contatos, microfone, câmera | não | — | — | o seletor de foto do aparelho não dá acesso à galeria inteira |
| **Dados criptografados em trânsito?** | **Login e Supabase: sim (HTTPS). Jogo online (ENet): não** | — | — | **Achado:** a sessão/token vai pela ENet sem criptografia (`CONTA_LOJA.md` (b)); responder "sim" só depois do DTLS (etapa E2). [A CONFERIR] |
| Pedido de exclusão | sim | — | — | link da página web |

---

## 2. Tela de idade e autorização do responsável (o "termo" pedido pelo Marco)

### 2.1 Regras propostas

| Faixa | De onde vem | O que acontece |
| --- | --- | --- |
| **18+** | sinal do Google ou data digitada | joga tudo; aceita os Termos sozinho |
| **16–17** e **13–15** | sinal do Google ou data digitada | precisa do **termo de autorização do responsável**. Até autorizar: Campanha, fretes e corrida rápida **liberados**; **online com amigos e compras desligados** (ECA Digital art. 21, parágrafo único: interação limitada por padrão; art. 18, II: compras restritas) |
| 13–17 com **conta supervisionada (Family Link)** | sinal do Google com `ageRangeSource = TIER_B` | a supervisão do Google conta como a do responsável: online liberado; compras liberadas **com a aprovação do responsável no Google** (o Family Link pede); o nosso limite de gasto continua valendo [ADVOGADO: se basta] |
| **menos de 13** | sinal do Google ou data digitada | **bloqueado** com tela neutra ("Este jogo é para 13 anos ou mais"); nada é salvo além da faixa. **Decidido pelo Marco (T-491)**; o advogado confere [ADVOGADO] |

Regras do registro:
- Guardar só a **faixa**, o **mês/ano** (para saber quando faz 13, 16 e 18 anos), a **origem** (`play_signal` ou
  `declared`), a data e a **versão do termo** aceito. Nunca o dia de nascimento, nunca documento. (ECA Digital art. 13: o
  dado da idade só serve para isso.) [CONFIRMADO o art. 13]
- A data digitada **não pode ser trocada à vontade**: a 1ª correção é livre em até 24 h; depois, só pelo suporte. Assim um
  menor não "vira maior" para destravar a compra.
- **Sem dica da resposta "certa"** na tela (tela neutra): sem "você tem mais de 18?", sem valor já preenchido.
- O jogo **pergunta de novo** quando a faixa vence (aniversário de 16 ou 18 anos: a tela de autorização some ou muda).
- Online, o servidor guarda a faixa junto da conta (não confiar no aparelho, regra P64). Offline vale a última cópia.

### 2.2 De onde vem a idade (ordem)

1. **Android: Play Age Signals API** (beta; segundo a documentação do Google, responde no Brasil desde 17/03/2026 por causa
   do ECA Digital [A CONFERIR na página v3]). Campos usados (página lida, [CONFIRMADO]): `ageLower`, `ageUpper`,
   `ageRangeSource` (TIER_A = a pessoa informou ao Google; TIER_B = idade gerida pelo responsável; TIER_C/D = verificada),
   `significantChangeStatus`, `installId`. Segundo o resumo da documentação v3, no Brasil o estado do usuário volta só como
   "declarado" ou "desconhecido". [A CONFERIR]
   - Precisa de um plugin Android pequeno (como o do login nativo, T-457) e, de preferência, da Play Integrity API. [A CONFERIR]
2. **Sem sinal** (PC, sinal não compartilhado, fora do Brasil): **mês e ano de nascimento** digitados.
3. **Antes da 1ª compra** (qualquer idade, só se a idade veio digitada): a tela pede para confirmar a data de novo.

Ponto para o advogado: a lei proíbe a autodeclaração **no caso do art. 9º** (conteúdo impróprio a menores de 18). Não
somos esse caso (jogo 13+), mas o guia da ANPD de "mecanismos confiáveis de aferição de idade" e a fiscalização de 2027
vão olhar o **nível de risco** de cada serviço. Com loja de dinheiro real, o risco sobe. [ADVOGADO]

### 2.3 Mockups em texto

**Tela 1: Idade** (1ª abertura, antes do Boas-vindas; só aparece se o Google não mandar a idade)
```
+------------------------------- aço: ANTES DE COMEÇAR -------------------------------+
| [vidro:  Em que mês e ano você nasceu?                                            ] |
| [        [ Mês  ▼ ]   [ Ano  ▼ ]        (nenhum valor já marcado)                 ] |
| [        Usamos só para ajustar o jogo à sua idade. Não pedimos documento.         ] |
| [        Saiba mais: Política de Privacidade                                       ] |
|                                                              [ CONTINUAR ] neon     |
+-------------------------------------------------------------------------------------+
```

**Tela 2a: menos de 13** (fim; nada é salvo além da faixa)
```
+---------------------------------- aço: QUASE LÁ ------------------------------------+
| [papel:  Chrome Dynasty é para quem tem 13 anos ou mais.                          ] |
| [        Volte quando fizer 13. Até lá, a estrada espera por você!                ] |
|                                                                 [ FECHAR O JOGO ]   |
+-------------------------------------------------------------------------------------+
```

**Tela 2b: 13 a 17 anos, sem conta supervisionada** (o "termo" pedido pelo Marco)
```
+------------------------- aço: AUTORIZAÇÃO DO RESPONSÁVEL ---------------------------+
| [papel: PEÇA PARA SEU PAI, MÃE OU RESPONSÁVEL LER ESTA TELA                        ] |
| [  O que é o jogo: corrida de caminhões decorados. Online só com amigos por código,] |
| [  sem chat. Compras com dinheiro real só se você autorizar (vem DESLIGADO).       ] |
| [  Dados: nome no jogo, progresso e faixa de idade. Sem anúncios. [Ver a política] ] |
| [  [ ] Sou o responsável legal por este jogador, li os Termos de Uso e a           ] |
| [      Política de Privacidade e autorizo o uso do jogo.                           ] |
| [  Crie um PIN de 4 números para o Painel do responsável: [ _ _ _ _ ] [ _ _ _ _ ]  ] |
| [  Compras com dinheiro real:  (o) desligadas   ( ) ligadas, até R$ [100] por mês  ] |
| [  Online com amigos:          (o) ligado        ( ) desligado                     ] |
|                                                                                      |
| [JOGAR SEM AUTORIZAÇÃO AGORA] (offline, sem compras)        [ AUTORIZAR ] neon      |
+--------------------------------------------------------------------------------------+
```
- "Jogar sem autorização agora": Campanha, fretes e corrida rápida; online e compras desligados; a tela volta na próxima
  vez que o jogador tentar o online ou a loja.
- Ficam gravados: data e hora, versão do termo, as escolhas, "método = PIN no aparelho". Não pedimos nome nem e-mail do
  responsável (menos dado). [ADVOGADO: se isso basta como prova do consentimento ou se precisa de e-mail do responsável]

**Tela 2c: conta supervisionada (Family Link)**
```
+----------------------------- aço: CONTA SUPERVISIONADA -----------------------------+
| [vidro: Sua conta Google é supervisionada pelo seu responsável (Family Link).      ] |
| [       Compras com dinheiro real pedem a aprovação dele no Google.                ] |
| [       Ele também pode usar o Painel do responsável aqui no jogo (Opções > Conta).] |
|                                                              [ CONTINUAR ] neon     |
+-------------------------------------------------------------------------------------+
```

**Tela 3: Painel do responsável** (Opções > Conta > Responsável; pede o PIN)
```
+------------------------------ aço: PAINEL DO RESPONSÁVEL ---------------------------+
| [vidro: Compras com dinheiro real   [DESLIGADAS] [LIGADAS]   Limite/mês R$ [100]   ] |
| [       Gasto este mês: R$ 0,00                     [Ver histórico de compras]      ] |
| [       Online com amigos           [LIGADO] [DESLIGADO]                           ] |
| [       Tempo de jogo: hoje 0h40 · 7 dias 4h10    Limite diário [sem limite ▼]     ] |
| [       [TROCAR PIN]   [TIRAR A AUTORIZAÇÃO]   Esqueci o PIN: fale com o suporte   ] |
+-------------------------------------------------------------------------------------+
```
Cobre o art. 18 do ECA Digital: I (configurar conta), II (restringir compras), IV (métricas de tempo), V (ligar/desligar
salvaguardas), VI (em português). O III (ver adultos com quem o menor fala) vira "lista de amigos" do online. [ADVOGADO]

**Tela 4: aceite dos termos** (Boas-vindas, para todos; o texto atual da T-456 ainda não tem os links)
```
|  Ao continuar você aceita os Termos de Uso e a Política de Privacidade.   [Termos] [Privacidade] |
```
Para 13–17, quem aceita é o responsável na Tela 2b.

---

## 3. Limites que o jogo aplica sozinho (todas as idades e menores)

| Regra | Todos | 13–17 |
| --- | --- | --- |
| Nada aleatório pago | sim (ECA Digital art. 20) | sim |
| Dupla confirmação para dinheiro real, foco no CANCELAR | sim | sim |
| Sem contagem regressiva, sem "compre agora" | sim | sim |
| Loja nunca abre sozinha; sem notificação de oferta | sim | sim |
| Compras com dinheiro real | ligadas (depois do advogado) | **desligadas até o responsável ligar** (Marco, T-491) |
| Limite de gasto por mês | — | **R$ 100 por mês** (Marco, T-491) |
| Pacote "Carga cheia" (R$ 250) | visível | **escondido** (Marco, T-491) |
| VIP (assinatura) | sim | só com conta supervisionada ou com o responsável ligando no painel |
| Online com amigos | sim | **desligado até autorizar** (proposta) |
| Anúncio personalizado | não há anúncio | **nunca** (ECA Digital arts. 22 e 26) |

---

## 4. Rascunhos de texto (português; os colchetes são para preencher)

### 4.1 Termos de Uso (rascunho) [ADVOGADO]

> **Termos de Uso — Chrome Dynasty: Truck Dekotora**
> Versão [1.0], de [data]. Responsável: [nome completo do Marco], pessoa física, [CPF ou CNPJ, ver nota], contato
> [e-mail de suporte].
>
> **1. Aceite.** Ao jogar você aceita estes Termos e a Política de Privacidade. Se tiver entre 13 e 17 anos, seu
> responsável legal precisa aceitar por você na tela "Autorização do responsável".
>
> **2. Idade.** O jogo é para pessoas com 13 anos ou mais. Usamos o sinal de idade do Google Play ou a data que você
> informa. Informar uma idade falsa pode levar à suspensão da conta.
>
> **3. Conta.** Você pode jogar como convidado ou entrar com o Google. O convidado guarda o progresso no aparelho e no
> nosso servidor; se você trocar de aparelho sem ligar a conta ao Google, pode perder o progresso. Uma pessoa, uma conta.
> Não venda, empreste nem compartilhe sua conta.
>
> **4. Conduta.** É proibido: usar nome ofensivo; trapacear; alterar o jogo, o save ou a comunicação com o servidor;
> explorar falhas para ganhar vantagem; atrapalhar o jogo de outras pessoas. Podemos trocar um nome ofensivo e
> suspender contas que descumprirem estes Termos, sempre com aviso e com direito de pedir revisão pelo suporte.
>
> **5. Itens virtuais.** Peças, pinturas, iene (¥), Fama, gemas e prêmios do Passe são uma **licença de uso dentro do
> jogo**, pessoal e intransferível. Eles não têm valor em dinheiro, não podem ser trocados por dinheiro nem levados para
> outro jogo, e nunca são vendidos de forma aleatória (não existe caixa-surpresa).
>
> **6. Compras.** Compras com dinheiro real são feitas pelo Google Play, com o preço mostrado na janela do Google. As
> regras de pagamento, reembolso e arrependimento estão na Política de Compras. Gemas e Passe seguem a Política de Gemas
> e as Regras do Passe. A assinatura VIP segue os Termos do VIP.
>
> **7. Online.** O online é só com amigos, por código, sem chat. O servidor pode ficar fora do ar para manutenção. As
> regras de jogo justo valem para todos: o que se compra é aparência e atalho de tempo, nunca velocidade.
>
> **8. Mudanças no jogo.** O jogo recebe atualizações que podem mudar conteúdo, preços em ¥ e equilíbrio. Itens comprados
> com dinheiro real não são retirados por causa de atualização; se um item deixar de existir, damos um equivalente ou o
> valor de volta em gemas. [ADVOGADO]
>
> **9. Fim do jogo.** Se o jogo for encerrado, avisamos com pelo menos [90] dias e paramos de vender antes. [ADVOGADO]
>
> **10. Propriedade intelectual.** O jogo, as artes, as músicas e os textos pertencem a [Marco / GDM] ou aos seus
> licenciadores (lista em Opções > Sobre > Créditos).
>
> **11. Responsabilidade.** Fazemos o possível para o jogo funcionar, mas ele pode ter falhas. Nada nestes Termos tira
> direitos que você tem pelo Código de Defesa do Consumidor. [ADVOGADO]
>
> **12. Mudanças nestes Termos.** Avisamos dentro do jogo antes de valer. Mudança importante pede um novo aceite.
>
> **13. Lei e foro.** Lei brasileira; foro do domicílio do consumidor. [ADVOGADO]
>
> **14. Contato e denúncia.** [e-mail de suporte]. No online, toque no nome de um jogador para denunciar.

Nota: comércio eletrônico costuma ter de mostrar nome e CPF/CNPJ e endereço do fornecedor (Decreto 7.962/2013, art. 2º).
Na venda pelo Google Play o Google também mostra dados do desenvolvedor. Pessoa física expondo CPF e endereço pode
preferir MEI/CNPJ ou endereço comercial. [ADVOGADO] [A CONFERIR]

### 4.2 Política de Privacidade (nova; troca `docs/POLITICA_PRIVACIDADE.md`) [ADVOGADO]

> **Política de Privacidade — Chrome Dynasty: Truck Dekotora** · versão [1.0], [data]
>
> **Quem cuida dos seus dados (controlador):** [nome do Marco], pessoa física, [e-mail]. Canal para assuntos de
> privacidade: [e-mail]. [ADVOGADO: encarregado/DPO — agente de pequeno porte tem regra mais leve]
>
> **Que dados usamos e para quê**
>
> | Dado | Para quê | Base legal (LGPD) |
> | --- | --- | --- |
> | Identificador da conta e, se você entrar com Google, o identificador e o **e-mail** da conta Google | criar e abrir sua conta | execução do contrato (art. 7º, V) |
> | Nome no jogo, número (#1234), código de amigo, personagem, avatar da galeria | aparecer para seus amigos | execução do contrato |
> | Progresso (dinheiro do jogo, Fama, peças, Campanha, estatísticas) | salvar e jogar em outro aparelho | execução do contrato |
> | Compras (número do pedido do Google, produto, preço, estado) e extrato de gemas | entregar o que você comprou, estornos, evitar fraude | contrato, obrigação legal (fiscal), legítimo interesse (fraude) |
> | Faixa de idade, mês/ano de nascimento e registro da autorização do responsável | ajustar o jogo à idade (ECA Digital) | obrigação legal; para menores, o melhor interesse (art. 14) [ADVOGADO] |
> | Endereço IP e registros técnicos do servidor | conectar ao online, segurança | legítimo interesse |
>
> **O que não fazemos:** não mostramos anúncios, não criamos perfil de comportamento, não vendemos dados, não pedimos
> localização, contatos, câmera ou microfone. A foto que você escolhe do aparelho **fica só no aparelho**.
>
> **Com quem compartilhamos:** Supabase (banco de dados e login; [região do servidor: conferir no painel]), Google (login
> e pagamento), [empresa do servidor do online]. Eles só tratam os dados para nós. Pode haver **transferência para fora
> do Brasil** (servidores do Supabase e do Google). [ADVOGADO]
>
> **Por quanto tempo:** conta e progresso até você excluir a conta; registros de compra pelo prazo exigido pela lei
> fiscal ([5] anos) [ADVOGADO]; registros técnicos do servidor por [30] dias.
>
> **Seus direitos:** confirmar, ver, corrigir, levar (portabilidade) e apagar seus dados, e retirar o consentimento.
> Peça pelo e-mail. **Excluir a conta:** Opções > Conta > Excluir conta, ou na página [link]. A conta é apagada em 7 dias
> (você pode desistir nesse prazo). Ficam só os registros de compra exigidos por lei.
>
> **Crianças e adolescentes:** o jogo é para 13 anos ou mais. De 13 a 17 anos, o responsável autoriza e controla compras,
> online e tempo de jogo no Painel do responsável.
>
> **Segurança:** login e banco de dados usam conexão criptografada (HTTPS). [Só escrever "o jogo online também" depois
> do DTLS.]
>
> **Mudanças:** avisamos no jogo; a data da versão fica no topo.

### 4.3 Termo de idade e autorização do responsável (texto da Tela 2b, versão longa no site) [ADVOGADO]

> **Autorização do responsável — versão [1.0]**
>
> Eu, responsável legal pelo jogador deste aparelho/conta, declaro que li os Termos de Uso e a Política de Privacidade
> de Chrome Dynasty: Truck Dekotora e **autorizo** o uso do jogo, nas condições abaixo:
> 1. Compras com dinheiro real: [desligadas] / [ligadas até R$ __ por mês]. Posso mudar no Painel do responsável.
> 2. Online com amigos (por código, sem chat): [ligado] / [desligado].
> 3. O jogo guarda o nome no jogo, o progresso, a faixa de idade (mês/ano) e esta autorização (data, hora e escolhas).
>    Não guarda meus dados.
> 4. Posso **tirar esta autorização** a qualquer momento no Painel do responsável ou pelo e-mail [suporte]. Sem ela, o
>    jogo continua só no modo offline, sem compras.
> 5. Posso pedir para ver ou apagar os dados do jogador pelo e-mail [suporte] ou em Opções > Conta > Excluir conta.
>
> O PIN que eu criar protege o Painel. Se eu esquecer, falo com o suporte.

### 4.4 Política de compras, reembolso e arrependimento [ADVOGADO]

> **Compras com dinheiro real**
> - Todas passam pelo **Google Play**. O preço em reais é o da janela do Google; o jogo mostra o mesmo preço antes.
> - Antes de pagar você vê **tudo o que recebe**. Nada é sorteado.
> - Pagamento "pendente" (por exemplo boleto): o item chega quando o Google confirmar.
> - Recebeu o item? Se algo não chegou, use Opções > Conta > Restaurar compras ou escreva para [suporte] com o número
>   do pedido do Google (começa com "GPA.").
>
> **Reembolso e arrependimento**
> - Você pode pedir reembolso ao Google Play pelas regras do Google ([link da ajuda do Google]).
> - **Direito de arrependimento (CDC, art. 49):** [ADVOGADO: como aplicar a item digital já usado; proposta: pedidos em até
>   7 dias são atendidos pelo suporte para gemas **não gastas** e itens **não usados**; o que foi usado ou gasto
>   segue a regra do Google]
> - Quando uma compra é estornada (reembolso ou contestação no cartão), o item volta a ficar trancado. Para gemas, veja a
>   Política de gemas.
>
> **Menores de 18:** compras só com o responsável ligando no Painel do responsável (ou com a aprovação do Family Link).

### 4.5 Política de gemas (moeda do jogo) — inclui as decisões da T-488

> - Gemas (◆) são uma moeda **só deste jogo**. Não valem dinheiro, não viram iene, não são trocadas, vendidas nem
>   transferidas para outra pessoa ou outro jogo. Não vencem.
> - Você ganha gemas jogando (1ª vitória contra cada chefe, conquistas, faixa grátis do Passe) ou compra pacotes.
> - Gemas compram **aparência e tempo**: peças raras e lendárias (a mesma peça que o iene compra), itens só visuais,
>   kits dos chefes, encher o tanque ou terminar um conserto. **Nunca** compram motor, turbo, escape, pneus, freio-motor,
>   carrocerias ou velocidade. **Gema nunca recupera o pagamento de uma corrida.** (decidido por sugestão, T-488)
> - Máximo de **2 atalhos de tempo por dia**.
> - O saldo fica no nosso servidor; sem internet, gema não se gasta.
> - Ordem de gasto: **primeiro as gemas grátis, depois as compradas**.
> - **Estorno:** se um pacote de gemas for estornado, as gemas dele saem do saldo. Se o saldo ficar negativo, os
>   **itens comprados com gema mais recentes voltam a ficar trancados** até o saldo voltar a zero; atalhos de tempo já
>   usados não são desfeitos, e você não pode gastar gema enquanto o saldo estiver negativo. (decidido por sugestão, T-488)

### 4.6 Regras do Passe (texto do botão "REGRAS")

> - Cada temporada tem 50 níveis. Você ganha XP correndo: vitória 100, derrota 50, corrida rápida 20, 1ª vitória do dia +100.
>   Máximo de 700 XP por dia (1.400 na última semana).
> - **Grátis** para todos; **Premium** (R$ 49,99, US$ 9,99; só com dinheiro real) libera a 2ª faixa: só aparência e gemas. Comprou tarde? Recebe na hora
>   tudo dos níveis que já fez.
> - Todos os prêmios são fixos e aparecem antes. Nada é sorteado.
> - **O Passe não vence:** depois da temporada você pode continuar o Passe antigo. Nada que você ganhou se perde.
> - **Terminou?** Depois do nível 50, cada 600 XP vira **2.500 ¥** (só iene, sem gemas nem itens).

### 4.7 Termos da assinatura VIP [ADVOGADO]

> - VIP custa **R$ 14,99 por mês** e **renova sozinho** todo mês pelo Google Play até você cancelar.
> - Cancelar: Google Play > Pagamentos e assinaturas > Assinaturas > Chrome Dynasty > Cancelar. O VIP vale até o fim do
>   mês já pago.
> - O que o VIP dá: [+1 vaga de caminhão, acelerar automático nas corridas online, vale diário de oficina, troca de nome
>   1 vez por semana, modo foto, 2º mecânico, +5 montagens salvas, 1 visual por mês, selo]. **Não** dá iene, Fama, gemas
>   nem velocidade.
> - Ao cancelar com 4 caminhões, você escolhe qual fica trancado; ele não é apagado e volta quando assinar de novo.
> - Ao cancelar você **não perde nada que já recebeu**; perde só as conveniências dali em diante.
> - Sem teste grátis que vira cobrança sem aviso. Mudança de preço é avisada antes, pelas regras do Google.

### 4.8 Excluir conta (tela no jogo e página web)

Tela (Opções > Conta > Excluir conta):
```
+----------------------------------- aço: EXCLUIR CONTA ------------------------------------+
| [papel: Isto apaga sua conta, seu progresso, seu nome e suas compras neste jogo.          ] |
| [       Itens comprados com dinheiro real NÃO voltam. A exclusão acontece em 7 dias;      ] |
| [       até lá você pode desistir entrando de novo.                                       ] |
| [       Ficam só os registros de compra que a lei manda guardar.                          ] |
| [  Digite EXCLUIR para confirmar: [__________]                                            ] |
| [CANCELAR]* (foco)                                               [ EXCLUIR CONTA ] (vermelho, com tampa) |
+-------------------------------------------------------------------------------------------+
```
Página web (exigência do Google; pode ser um formulário simples): título "Excluir conta — Chrome Dynasty: Truck Dekotora
(GDM)", campos "código de amigo" e "e-mail para resposta (opcional)", texto igual ao da tela e o prazo (7 dias). As funções
do banco já existem (`request_account_deletion`, `cancel_account_deletion`, `srv_mark_deletion_done` em
`docs/conta/supabase_schema.sql`); falta a tela e a página.

### 4.9 Aviso de saúde (1ª abertura, uma vez)

> Este jogo tem luzes que piscam, raios e clarões. Se você tem sensibilidade a luzes, ligue **Reduzir clarões** e
> **Reduzir efeitos da interface** em Opções. Faça pausas.

---

## 5. Ordem sugerida

1. Agora (sem custo): o Marco escolhe o e-mail de suporte e se continua pessoa física (pergunta 7.2).
2. **Para a demo** (sem compras): Termos de Uso, Política de Privacidade nova, Tela de idade + bloqueio de menor de 13 +
   autorização simples para 13–17 (online desligado até autorizar), Excluir conta (no app e na web), aviso de saúde,
   créditos, canal de denúncia, formulários do Play (Segurança dos dados, IARC, público-alvo). Advogado revisa os 3
   primeiros.
3. **Antes de vender:** Política de compras, Política de gemas, Regras do Passe, Painel do responsável completo (compras,
   limite, tempo), Play Age Signals, revisão do advogado de tudo.
4. **Com o VIP:** Termos do VIP.

---

## 6. O que precisa de advogado (levar esta lista)

**Quando (decisão do Marco, T-491, 2026-11-23): ANTES de ligar qualquer compra** (gemas, Passe, VIP, americana, kits).
Nenhum interruptor de compra liga sem a revisão desta lista; `compra_real` continua travado desligado no código até lá.
Regras de menores já decididas pelo Marco (T-491), para o advogado conferir se bastam: menores de 13 bloqueados; 13–17 com
compras desligadas até o responsável autorizar e, depois, limite de R$ 100 por mês; pacote de R$ 250 escondido para 13–17.

1. A tela de idade com **data digitada** basta para um jogo 13+ com loja? Ou precisa sempre do sinal do Google/
   verificação mais forte (ECA Digital arts. 9º–15, guia da ANPD de aferição de idade)?
2. **Bloquear menores de 13** é o certo, ou o jogo é de "acesso provável" por crianças e precisa aceitá-las com os pais?
3. O **termo com PIN no aparelho** prova o consentimento do responsável (ECA Digital, LGPD art. 14)? Ou precisa de e-mail
   do responsável / conta Google do responsável?
4. O **art. 24** (contas até 16 anos vinculadas ao responsável; capítulo das redes sociais) vale para nós?
5. **Online com amigos para 13–17**: desligado por padrão até autorizar é suficiente (art. 21, parágrafo único)? E o que o
   art. 16 da Lei 14.852 exige de nós (canal de denúncia, transparência, recurso) para um online sem chat?
6. **Arrependimento de 7 dias** (CDC art. 49) para gemas e itens digitais: como escrever a regra?
7. Decreto 7.962/2013: o que precisa aparecer (CPF/CNPJ, endereço) e como fica para **pessoa física**? Vale abrir MEI?
8. Prazo de guarda dos registros de compra e base legal de cada dado (LGPD); precisamos de encarregado?
9. Transferência internacional (Supabase e Google fora do Brasil): o que escrever.
10. Cláusulas de fim do jogo, troca de item que deixa de existir e limitação de responsabilidade (o que o CDC permite).
11. Classificação indicativa com **cigarro aceso** do chefe: aceitar a classificação que sair ou tirar o cigarro?
12. Tributação da venda (pessoa física recebendo do Google): contador, não advogado.

---

## 7. Perguntas para o Marco

1. ✔ (T-491) Bloquear menores de 13 e compras desligadas para 13–17 até o responsável autorizar, limite R$ 100/mês,
   pacote de R$ 250 escondido: **sim**. Advogado: antes de ligar qualquer compra. (Online desligado para 13–17 até
   autorizar continua como proposta da seção 2.1.)
2. Continua **pessoa física** (CPF e endereço podem aparecer) ou pensa em **MEI/CNPJ**?
3. Qual **e-mail de suporte** usar nos termos e na página de exclusão?
4. Onde hospedar as páginas (termos, privacidade, exclusão): GitHub Pages, site próprio, Google Sites?
5. O **cigarro aceso** do chefe fica (pesa na classificação etária) ou sai?
6. Tem advogado em vista? A lista da seção 6 é o que levar (**antes de ligar qualquer compra**, Marco T-491).

---

## 8. Fontes (consultadas em 2026-11-19)

Lei e governo:
- [Lei 15.211/2025 (ECA Digital), texto compilado no Planalto](https://www.planalto.gov.br/ccivil_03/_ato2023-2026/2025/lei/L15211.htm) — arts. 9º, 12, 13, 17, 18, 20, 21, 22, 24, 26 e 41-A (vigência 17/03/2026, redação da Lei 15.352/2026); capítulos conferidos. [CONFIRMADO]
- [Lei 15.211/2025, publicação original na Câmara](https://www2.camara.leg.br/legin/fed/lei/2025/lei-15211-17-setembro-2025-797997-publicacaooriginal-176498-pl.html) [CONFIRMADO]
- [ANPD, página do ECA Digital](https://www.gov.br/anpd/pt-br/assuntos/eca-digital/eca-digital-english) — Decreto 12.880/2026, Decreto 12.622/2025, Lei 15.352/2026, etapas I (mar/2026), II (ago–nov/2026) e III (fiscalização a partir de jan/2027). [CONFIRMADO]
- [Lei 14.852/2024 (Marco Legal dos Jogos Eletrônicos), Planalto](https://www.planalto.gov.br/ccivil_03/_ato2023-2026/2024/lei/L14852.htm) — arts. 3º §2º, 15, 16 e 17. [CONFIRMADO]
- [Agência Gov: regras do ECA Digital](https://agenciagov.ebc.com.br/noticias/202608/eca-digital-conheca-as-regras-de-protecao-de-criancas-e-adolescentes-no-ambiente-online) [FONTE SECUNDÁRIA]
- [Migalhas: verificação de idade obrigatória nos games](https://www.migalhas.com.br/depeso/461777/verificacao-de-idade-obrigatoria-nos-games-e-agora) [FONTE SECUNDÁRIA]
- [O Antagonista: lojas e multa de até R$ 50 milhões](https://oantagonista.com.br/ladooa/entretenimento/o-eca-digital-obriga-lojas-de-jogos-e-aplicativos-a-checar-a-idade-de-quem-compra-sob-multa-de-ate-r-50-milhoes/) [FONTE SECUNDÁRIA] (o valor das multas não foi conferido no texto da lei)
- [IBDFAM: "acesso provável" e jogos](https://ibdfam.org.br/noticias/13679) [FONTE SECUNDÁRIA]
- Arrependimento: [IDEC sobre o Decreto 7.962/2013](https://idec.org.br/consultas/dicas-e-direitos/idec-destaca-direitos-do-consumidor-no-comercio-eletronico), [ConJur 2013: bens imateriais](https://www.conjur.com.br/2013-jun-09/alessandro-cruz-bens-imateriais-nao-dao-direito-arrependimento//?print=1) [FONTE SECUNDÁRIA; tema sem posição consolidada]

Google Play:
- [Play Age Signals: respostas](https://developer.android.com/google/play/age-signals/understand-age-signals-responses) (campos, faixas, TIER_A a D: página lida) [CONFIRMADO]
- [Play Age Signals: uso da API (v3, beta)](https://developer.android.com/google/play/age-signals/v3/use-age-signals-api) (Brasil desde 17/03/2026; estado só "declarado/desconhecido" no Brasil) [lido só pelo resumo da busca: A CONFERIR na página]
- [Android Developers Blog, jul/2026: Age Signals para todos](https://android-developers.googleblog.com/2026/07/google-play-age-signals-api-safer-experiences.html) [lido só pelo resumo da busca]
- [Política de Pagamentos do Google Play](https://support.google.com/googleplay/android-developer/answer/9858738?hl=en) — cobrança do Play, moeda virtual só no jogo, chances de itens aleatórios, preço igual ao da janela do Google. [CONFIRMADO]
- [Requisitos de exclusão de conta](https://support.google.com/googleplay/android-developer/answer/13327111?hl=en) [CONFIRMADO]
- [Teste fechado com 12 testadores por 14 dias (contas pessoais)](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en) [CONFIRMADO]

Não confirmado nesta tarefa (ficou [A CONFERIR]): texto atual da política de Assinaturas, do programa Famílias e de
Público-alvo; regra do endereço exibido para quem vende; perguntas exatas do questionário IARC; LGPD art. 14 e regras do
agente de pequeno porte (de memória).
