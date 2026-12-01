# Demo, jogo completo, pré-registro e compras no PC (T-537, 2026-11-30)

Pesquisa para o Marco decidir. Regras conferidas nas páginas oficiais em 2026-11-30 quando há link; o resto está marcado.

## 1. Perguntas do Marco, respostas curtas

| Pergunta | Resposta |
| --- | --- |
| Preciso lançar o jogo completo? | **Não.** A Play aceita publicar uma versão menor e depois atualizar o mesmo app. Antes de qualquer publicação vem o teste fechado (12 testadores, 14 dias) e o pedido de acesso à produção |
| Posso lançar a demo e depois o jogo? | Pode, mas **a escolha afeta o pré-registro** (seção 2) |
| Como deixo o jogo em pré-registro? | Só **depois** do teste fechado aprovado: conta pessoal nova fica com Produção e Pré-registro [travados até lá](https://support.google.com/googleplay/android-developer/answer/14151465) |

## 2. Pré-registro ([ajuda oficial](https://support.google.com/googleplay/android-developer/answer/9859047))

- Vale para app **ainda não lançado** em produção no país. Dura **no máximo 90 dias** por país; depois é obrigatório lançar.
- Antes: preencher as declarações de conteúdo do app e, de preferência, já ter versão em faixa de teste.
- No lançamento, quem se pré-registrou recebe aviso e a Play pode instalar sozinha (exige a permissão de cobrança no app;
  acima de 200 MB, só por Wi-Fi; acima de 2 GB não instala sozinha).
- Quem está num teste só se pré-registra se sair dele; pré-registro e teste podem rodar em países diferentes.
- **Prêmio de pré-registro** (opcional): um produto de compra única criado só para isso, preparado antes de começar, que
  não pode ser editado depois. Exige o Google Play Billing integrado.

### Três caminhos

| Caminho | Como é | A favor | Contra |
| --- | --- | --- | --- |
| **A (recomendado)** | Um app só (`com.gdm.chromedynasty`). Teste fechado → acesso à produção → **pré-registro do jogo completo** (até 90 dias) → lançamento. A **demo fica no PC**, pelo site, durante o pré-registro | usa o pré-registro; um app para cuidar; sem risco de política | quem tem Android só joga no teste até o lançamento |
| B | A demo vai para produção como o mesmo app e depois vira o completo por atualização | gente jogando no celular cedo; avaliações continuam | **sem pré-registro** do jogo completo; avaliações ruins da demo ficam |
| C | Demo como **segundo app** (`com.gdm.chromedynasty.demo`) publicada, completo em pré-registro | demo no celular + pré-registro | a Play proíbe [apps repetidos](https://support.google.com/googleplay/android-developer/answer/9899034) e não tem regra própria para demo: **risco**, confirmar com o suporte antes. Exige outro Client ID do Google |

**A demo nunca vende** (T-538: todos os interruptores da loja ficam desligados na edição demo).

Ordem no caminho A: (1) conta Play e declaração de comerciante; (2) chave de envio e AAB (T-561: limites atuais = módulo base 500 MB, cada asset pack 1,5 GB, total 4 GB, download
comprimido; acima de 200 MB a Play só avisa quem está no 4G); (3) itens
obrigatórios no jogo (termos, excluir conta, denunciar e bloquear); (4) teste fechado 14 dias; (5) acesso à produção
(análise ~7 dias); (6) pré-registro; (7) lançamento.

## 3. Compras no PC

O jogo **terá compras no PC iguais às do celular** (Marco, 2026-11-30). A demo não vende.

### Como funciona (qualquer provedor)

1. O jogador entra com a conta Google (convidado não compra: sem conta não há como devolver o item).
2. No jogo, "Comprar" abre o **navegador** na página de pagamento do provedor (o jogo nunca vê o cartão).
3. O provedor avisa o **nosso servidor** (webhook, por exemplo uma função no Supabase), que confere a assinatura do aviso
   e grava o direito na tabela `entitlements` (já existe no banco). O jogo só lê.
4. Estorno ou cancelamento: o aviso do provedor retira o direito.

Nada disso existe ainda. Precisa: modo conta ligado, função de webhook, tela de compra no PC, página de assinatura
(cancelar), conferência do preço no servidor.

### Provedores

| Provedor | O que é | Taxa vista | Observação |
| --- | --- | --- | --- |
| **Mercado Pago** | processador brasileiro (você é o vendedor: impostos, nota, estorno) | Pix 0,99%; cartão ~3,98% a 4,98% ([link de pagamento](https://www.mercadopago.com.br/ferramentas-para-vender/link-de-pagamento); taxa de assinatura **não confirmada**) | simples para Brasil; fraco para vender fora |
| **Xsolla** | revendedor oficial ("merchant of record") especializado em jogos: cuida de impostos de vários países | ~5% segundo terceiros (**não confirmei**: a página oficial deu erro) | pensado para moeda de jogo; contrato próprio |
| **Paddle** | revendedor oficial para software e jogos | 5% + US$ 0,50 (fonte secundária) | as [regras](https://www.paddle.com/help/start/intro-to-paddle/what-am-i-not-allowed-to-sell-on-paddle) listam **moeda virtual** como proibida: gemas podem ser recusadas |
| Stripe | processador | menor taxa nominal; Pix no Brasil só por convite | impostos por sua conta |

**Recomendação:** vendendo só no Brasil no começo, **Mercado Pago**; vendendo para vários países, **Xsolla** (pedir a
proposta). Taxa fixa por transação pesa em item barato: calcular com os preços reais. Antes de escolher, decidir os
países e falar com contador.

**Empresa:** pelo que sei, desenvolvimento de software/jogos **não está entre as atividades do MEI** (e há teto de
faturamento). Confirme com contador; o caminho comum é ME no Simples Nacional. Isso corrige a sugestão de MEI das
tarefas anteriores.

### Regras do Google que o PC não pode quebrar ([pagamentos](https://support.google.com/googleplay/android-developer/answer/9858738), [perguntas](https://support.google.com/googleplay/android-developer/answer/10281818))

- No app Android, tudo que é digital passa pelo **Google Play Billing**.
- O app e a ficha da Play **não podem citar nem ligar** para a loja do PC/web. Fora do app (site, redes) pode divulgar.
- **Item comprado no PC aparecer no celular:** a regra não diz claramente para um app que também vende; confirmar com o
  suporte da Play antes de prometer. O contrário (comprou no celular, usa no PC) não é regulado pelo Google.
- Existe no Brasil um programa piloto de "escolha do usuário" (outra cobrança dentro do app, junto com a do Google).

## 4. Perguntas para o Marco

1. Caminho A, B ou C? (recomendo **A**)
2. Vender só no Brasil no começo ou em vários países? (define o provedor)
3. Quando abrir a empresa e com qual contador?
