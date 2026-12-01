# Mapa de dados: registro das operações (LGPD art. 37) e formulário "Segurança dos dados" (T-535, 2026-11-30)

Interno. Retrato do que o código faz hoje. Atualize quando mudar login, servidor, loja ou plugin.

## Registro das operações

| Operação | Dados | Onde ficam | Quem acessa | Retenção | Estado |
| --- | --- | --- | --- | --- | --- |
| Jogo offline | progresso, opções, fotos do jogo, registro de vozes (teste) | aparelho (`user://`) | o jogador | até apagar | ativo |
| Idade e responsável (T-541) | faixa, mês/ano de nascimento (menor de 13: só a faixa), origem, data, versão dos termos aceita; 13 a 17: autorização (data, versão, escolhas, PIN só em hash) e tempo de jogo por dia (8 dias) | aparelho (`user://account/legal.json`) | o jogador / o responsável (Painel com PIN) | até apagar o jogo; tempo de jogo: 8 dias | ativo; o servidor ainda não recebe (modo conta desligado) |
| Conta convidado/Google | id; com Google: e-mail, nome, foto, id Google (`auth.users`) | Supabase | desenvolvedor (painel) | até exclusão | ativo, login Google nunca testado |
| Exclusão de conta (T-542) | pedido (data, origem app/web/email, estado); depois de feito, sem dono | Supabase `account_deletion_requests` e `audit_log` | desenvolvedor | conta: apagada 7 dias após o pedido (rotina `003_apagar_contas_7_dias.sql`); o registro do pedido fica sem dono | botão no jogo pronto; rotina a aplicar no Supabase |
| Cadastro | nome, #número, código de amigo, personagem, cabine, caminhão | Supabase `player_profiles` | desenvolvedor; nome/#/personagem públicos (`public_players`) | até exclusão | ativo |
| Multiplayer | código de jogador, nome, perfil de jogo, comandos, IP | servidor do online (JSON por código) | desenvolvedor; jogadores veem nome e caminhão | até exclusão; logs 6 meses (proposta) | só servidor de teste; sem criptografia |
| Save na nuvem | save do jogo | Supabase `player_saves` | desenvolvedor | até exclusão | desligado (`--account=on`) |
| Compras e gemas | pedido, produto, valor, saldo | Supabase | desenvolvedor | 5 anos (fiscal) | desligado |
| Testadores | e-mail Google | Grupo do Google, Play Console | desenvolvedor | até sair | não criado |
| Suporte | e-mail e mensagem | caixa de e-mail | desenvolvedor | 2 anos (proposta) | e-mail a definir |
| Site e download | IP e registros do provedor; idioma no navegador | Vercel, GitHub | provedores | do provedor | site no ar |

## Respostas para "Segurança dos dados" (Play Console)

| Pergunta / tipo | Resposta proposta |
| --- | --- |
| Coleta ou compartilha dados? | Coleta: sim. Compartilha (no sentido do Google): não (provedores atuam em nosso nome) |
| Criptografado em trânsito? | **Não**, enquanto o online (ENet) não tiver criptografia, mesmo com login em HTTPS |
| Como pedir exclusão | no jogo (Opções > Conta > Excluir conta) e link público da página "Excluir conta" |
| Informações pessoais | Nome (do Google e apelido no jogo), endereço de e-mail, IDs de usuário. Obrigatório: não (opcional). Fins: funcionalidade do app, gerenciamento de conta |
| Atividade no app | Progresso e interações do jogo no online. Fins: funcionalidade |
| Informações financeiras | Histórico de compras: só quando a loja ligar |
| Localização, contatos, fotos, áudio, arquivos, saúde, mensagens | não coletados (a foto escolhida não sai do aparelho) |
| Diagnóstico e falhas | não coletados |
| IDs do aparelho / publicidade | não coletados. [Conferir na ficha de dados do SDK do Google Sign-In antes de enviar] |
| Anúncios | não contém |
