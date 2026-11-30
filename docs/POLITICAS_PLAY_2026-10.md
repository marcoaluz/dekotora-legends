# Anúncio de políticas do Google Play de 29/10/2026: o que vale para nós (T-534)

Conferido em 2026-11-30 contra o APK de 27/11 (`builds/chrome-dynasty-completo-2026-11-27.apk`): alvo API 36, mínima 26,
permissões `INTERNET`, `VIBRATE`, `USE_BIOMETRIC`, `USE_FINGERPRINT` (as duas últimas vêm do componente de login do
Google). Fontes: [anúncio](https://support.google.com/googleplay/android-developer/answer/18100766),
[Japão](https://support.google.com/paymentscenter/answer/17595997),
[comerciante](https://support.google.com/googleplay/android-developer/answer/17594752),
[memória e DEX](https://support.google.com/googleplay/android-developer/answer/17492799).

## Ação do Marco

| Prazo | O quê | Detalhe |
| --- | --- | --- |
| **01/12/2026** | **Autorização para vendas do/para o Japão** | Só pega quem **vende** (fora do Japão para o Japão, ou do Japão para fora). Procure o convite no e-mail da conta de desenvolvedor, no Play Console e no Google Payments Center; se houver, clique e conclua. Sem isso, o Google **retém os pagamentos de todos os países**. Vale o prazo escrito no seu convite. Sem perfil de pagamentos e sem vendas, a página não diz que se aplica (não consegui confirmar). Há ainda um segundo formulário (lei de vendas parceladas), pedido a quem vende para o Japão: nome completo e endereço |
| **01/02/2027** (conta nova: na criação) | **Declarar se é comerciante** (Play Console > Gerenciar conta > Detalhes > Sobre você; depois, por app em Conteúdo do app) | Com compras e assinatura, pelos critérios do Google você tende a ser **comerciante**. Conta pessoal comerciante **mostra telefone e endereço** na loja (a partir de 01/03/2027) e pede o link dos Termos de Uso do app. "Não comerciante" só é opção citada para quem não distribui na Europa e no Reino Unido. Decidir com contador/advogado: pessoa física ou empresa (o MEI provavelmente não cobre desenvolvimento de jogos) e em quais países publicar. Quem não declara pode ter atualizações bloqueadas |
| **fev/2027** | **Memória** | Jogos: limite por faixa de aparelho (4 GB de RAM: 2,25 GB em primeiro plano; 6 GB: 2,75; 8 GB: 3,5), medido pelo P90 de 28 dias; imagens (bitmap) acima de 200 MB em segundo plano contam. **Ainda não medimos a memória total do jogo no celular**: medir antes do teste fechado |

## Não se aplica hoje

| Item do anúncio | Por quê |
| --- | --- |
| Otimização DEX (fev/2027) | só para jogos com mais de 50 MB de DEX; o nosso tem ~10 MB |
| Rede local | só para apps com alvo Android 17 (API 37). **Atenção no futuro:** quando subirmos o alvo, jogar com o servidor na mesma Wi-Fi (por IP local) vai pedir a permissão `ACCESS_LOCAL_NETWORK` e uma declaração. Com servidor na internet não precisa |
| Contatos, localização (obrigatória em 27/01/2027), todos os arquivos, acessibilidade, SMS e registro de chamadas | não pedimos nenhuma dessas permissões |
| AppFunctions, criptomoedas, anúncios para famílias, jogos para carros, XR | não usamos |
| Assinatura com desconto por elegibilidade (estudante etc.) | o VIP não tem desconto assim |
| Restauração de login sem toque (abr/2027) | jogos estão fora por enquanto |
| "30 dias para atualizar" | não há app publicado |

## Já atendido

- Alvo API 36; só 64 bits (arm64); alinhamento para páginas de 16 KB conferido (`zipalign -c -P 16`: OK).
- Sem caixa de recompensa.

## Recomendado

**Play Age Signals:** o Google está liberando para todos. Usar quando fizermos a tela de idade (ECA Digital).

## Outras exigências que valem para a publicação (não são novidade deste anúncio)

| Exigência | Estado |
| --- | --- |
| Política de privacidade em página pública e **link dentro do app** | página pronta (minuta); falta publicar e pôr o link no jogo |
| Excluir conta **no app** e por link na web | página pronta (minuta); **falta o botão no jogo** |
| Nomes visíveis a outros jogadores contam como conteúdo de usuário ([política](https://support.google.com/googleplay/android-developer/answer/9876937)): **aceitar os termos antes**, **denunciar e bloquear dentro do app** | **não existe no jogo** |
| [Assinatura](https://support.google.com/googleplay/android-developer/answer/9900533): preço, ciclo, renovação e cancelamento claros antes da compra, e atalho para cancelar dentro do app | conferir a tela do VIP antes de ligar |
| Cobrança pelo Google Play Billing | não integrada |
| Formulário de segurança dos dados, classificação, público-alvo | rascunho em `docs/legal/MAPA_DE_DADOS.md` e `docs/TERMOS_LEGAIS.md` |
| AAB com módulo base de até 200 MB | o APK tem ~447 MB (`docs/DISTRIBUICAO.md`) |
