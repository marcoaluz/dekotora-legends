# Conta, save e loja no Supabase (T-441) — APROVADA pelo Marco em 2026-11-17 (SQL aplicado em 2026-11-17, T-453)

Este é o banco de dados da conta do jogador, pensado para o projeto Supabase (PostgreSQL 17) que o Marco criou.
Ele vem do plano `docs/CONTA_LOJA.md` (seção c), adaptado ao Supabase. **Aplicado e conferido em 2026-11-17 (T-453).**

| Arquivo | Para quê |
| --- | --- |
| `supabase_schema.sql` | Cria tudo: tabelas, segurança, funções, gatilhos e dados iniciais. Um arquivo só, para colar no SQL Editor |
| `supabase_checagens.sql` | Consultas **só de leitura**, cada uma com o resultado certo escrito do lado |
| `README.md` | Este guia |

## A ideia em 6 linhas

1. **Quem é o jogador** fica com o Supabase Auth (`auth.users`). Ele cuida do login com Google e do convidado,
   e nós não guardamos senha nem sessão.
2. **Convidado** é um "login anônimo" do Supabase. Depois ele vira conta Google com "ligar identidade" (`linkIdentity`),
   e o **id continua o mesmo**, então nada precisa ser copiado.
3. Ao cadastrar (Google ou convidado), um **gatilho** cria o perfil com o nome provisório "Jogador", um #número e um código de amigo.
4. O **jogo (cliente)** só **lê** o que é dele. Ele nunca escreve em tabela nenhuma.
5. O **servidor Godot** escreve tudo (save, direitos, compras, gemas) com a chave secreta, pelas funções `srv_*`.
   Cada chamada é uma transação: ou grava tudo, ou nada.
6. A **leitura pública** se limita a nome, #número e personagem (view `public_players`), ao catálogo ativo e às configs públicas.

## As tabelas

| Tabela | O que guarda | Quem lê | Quem escreve |
| --- | --- | --- | --- |
| `player_profiles` | Nome + #número ("Tigre de Osaka #4821"), código de amigo, papel (`player`/`tester`/`admin`), situação, personagem, cabine e caminhão iniciais, quando terminou o cadastro | O dono | Servidor (e o gatilho de cadastro) |
| `player_saves` | O save do jogo (o mesmo JSON do `GameState`), com `rev` (contador de versões) | O dono | Servidor, **depois de conferir** |
| `products` | Catálogo da loja. O id é o mesmo do Google Play Console. Preço = só referência ("a_confirmar") | Todos, só os ativos | Marco/servidor |
| `product_grants` | O que cada produto entrega (`cab:americana`, ou `gems` × 100) | Todos, só de produto ativo | Marco/servidor |
| `purchases` | Uma linha por recibo do Google. O recibo é **único**: o mesmo recibo nunca vale duas vezes | O dono, **sem** o recibo e sem a resposta bruta do Google | Servidor |
| `entitlements` | Direitos: "esta conta pode usar a cabine americana". **É isto que libera item pago** | O dono | Servidor |
| `gem_ledger` | Extrato de gemas (+compra, −gasto, −estorno). Saldo = soma. Nunca se edita uma linha | O dono | Servidor |
| `account_deletion_requests` | Pedidos de exclusão de conta (Google Play e LGPD) | O dono | O próprio jogador (pela função), e o servidor |
| `audit_log` | Diário: cadastro, compra, estorno, troca de papel... Sem e-mail, IP nem recibo | **Ninguém** do cliente | Servidor e funções do banco |
| `game_config` | Configuração chave/valor: manutenção, versão mínima, interruptores da economia, loja aberta, regras do nome, teto de gemas | Todos, só as `is_public` | Marco (Table Editor) |

Views (consultas prontas, que respeitam a segurança de quem consulta):
- `public_players`: nome, #número e personagem de quem terminou o cadastro. É a única leitura pública de jogadores.
- `my_purchases`: as minhas compras, sem o recibo.
- `my_gem_balance`: o meu saldo de gemas. Se a conta nunca teve gema, não aparece linha nenhuma.

## Como aplicar (coordenador, no painel do Supabase)

**Antes, no painel (Authentication):**
1. **Sign In / Providers → Anonymous sign-ins: ligar.** O convidado depende disso.
2. **Manual linking: ligar.** Sem isso, o convidado não consegue virar conta Google (`linkIdentity`).
3. **Google: ligar.** Precisa do "Client ID" do Google Cloud: o tipo Web e o do Android (impressão SHA-1 da chave de assinatura).
   Isso entra na etapa E1/E4 do plano e pode ficar para depois.
4. **CAPTCHA (Cloudflare Turnstile) para o login anônimo:** o Supabase recomenda com ênfase, porque sem isso qualquer
   um cria milhares de convidados. O limite padrão é de 30 por hora por IP.
5. Não usamos e-mail e senha: dá para deixar o provedor "Email" desligado.

**Aplicar o esquema:**
1. **SQL Editor → New query**, colar o `supabase_schema.sql` inteiro e clicar em **Run**. O certo é aparecer "Success. No rows returned".
2. Pode rodar de novo sem problema: o que já existe fica como está, e as edições feitas no catálogo e na config não são apagadas.
3. Se der erro, **nada** fica pela metade (o arquivo roda numa transação só). Copie a mensagem de erro e ela serve para a correção.

**Conferir:** abrir o `supabase_checagens.sql` e rodar **uma consulta de cada vez** (selecionar o trecho e usar "Run selected").
Cada consulta diz qual é o resultado certo. As mais importantes:
- **C2** e **C4** e **C5** e **C9** precisam voltar com **0 linhas**. Elas provam que existe RLS em todas as tabelas,
  que nenhuma política deixa escrever e que o cliente não pode chamar as funções do servidor.
- **C7**: o recibo e a resposta do Google ficam escondidos do cliente.
- **C16**: o banco "finge" ser o jogo (primeiro sem login, depois logado como o primeiro usuário). Termina em ROLLBACK,
  então não grava nada.

**Teste de ponta a ponta (depois de ligar o login anônimo):** em Authentication → Users → "Add user" ainda não cria
convidado. O jeito mais simples é o jogo (ou um `curl`) chamar `POST <URL>/auth/v1/signup` com `{}` e a chave
publicável. Feito isso, a C13 deve dar 0 (o gatilho criou o perfil) e o perfil aparece em `player_profiles`.

**Advisors (Database → Advisors):** é esperado um aviso do tipo "função SECURITY DEFINER executável por anon/authenticated"
em `public_player_list`, `request_account_deletion`, `cancel_account_deletion` e `my_entitlement_keys`. Elas são assim
de propósito: só usam `auth.uid()` ou só devolvem nome, #número e personagem. Qualquer **erro** (não aviso) de RLS
desligada precisa ser corrigido.

## Funções do servidor (`srv_*`, só com a chave secreta)

Todas respondem `{"ok": true, ...}` ou `{"ok": false, "error": "<código>"}`. O Godot chama por HTTPS:
`POST <URL>/rest/v1/rpc/<função>`, com o corpo em JSON e os parâmetros pelo nome.

| Função | Quando o servidor chama |
| --- | --- |
| `srv_ensure_profile(user)` | Ao conectar, se por algum motivo o gatilho não criou o perfil |
| `srv_get_account(user)` | Ao conectar: perfil, rev do save, direitos e gemas, tudo de uma vez (vira o `s_welcome`) |
| `srv_complete_onboarding(user, nome, personagem, cabine, caminhão)` | Fim da primeira abertura. A cabine paga é recusada sem direito, e o caminhão inicial precisa estar em `onboarding.defaults.start_bodies` (hoje só `leve`) |
| `srv_set_display_name(user, nome, forçar)` | Troca de nome: a primeira é grátis, depois uma a cada 30 dias (`name.rules`). O **filtro de palavrões fica no Godot**, antes desta chamada |
| `srv_put_save(user, rev_base, versão, json)` | Gravar o save **já conferido**. Só grava se ninguém gravou no meio (`rev_conflict`). Joga fora qualquer `entitlements` que venha no JSON |
| `srv_record_purchase(user, produto, recibo, estado, ...)` | Depois de conferir o recibo na API do Google. `pending` não libera nada, `verified` libera. Repetir é seguro |
| `srv_mark_purchase(recibo, 'acknowledged' \| 'consumed')` | Depois de avisar o Google (reconhecer o item permanente, ou consumir as gemas) |
| `srv_revoke_purchase(recibo, motivo)` | Estorno ou cancelamento: tira o direito e lança as gemas como negativas |
| `srv_transfer_purchase(recibo, user)` | "Restaurar compras" de um recibo que estava em outra conta nossa (no máximo 3 vezes por ano) |
| `srv_grant_entitlement` / `srv_revoke_entitlement` | Dar ou tirar direito sem compra: `tester`, `legacy`, `gift`, `pass`, `admin` |
| `srv_set_role(user, papel)` | Transformar em `tester` (com o papel, todo item pago fica liberado) |
| `srv_spend_gems(user, quantidade, motivo, chave_única)` | Atalho de espera. Confere o saldo e o teto do dia (`gems.rules`) |
| `srv_merge_accounts(de, para, qual_save)` | Tela "qual progresso manter?". Compras, direitos e gemas vão juntos; ¥ e Fama **não somam** |
| `srv_mark_deletion_done(pedido)` | Depois de apagar o usuário no Auth (a exclusão no Auth apaga o perfil, o save, os direitos e as gemas em cascata) |

Funções que o **jogo** (cliente logado) pode chamar: `request_account_deletion('app'|'web')`, `cancel_account_deletion()`
e `my_entitlement_keys()`. Elas sempre agem sobre a conta do próprio token, nunca sobre um id passado por parâmetro.

## O que o servidor Godot faz com o JWT do Supabase

O jogo faz login no Supabase e recebe um **access token**, um JWT que vale 1 hora e se renova com o "refresh token".
O servidor **não confia no cliente** (P64), então segue estes passos:

1. Pela conexão (ENet; DTLS planejado na fase 3 do docs/ONLINE_PLANO.md, ainda não feito), o cliente manda o access token, **nunca o id do usuário**.
2. O servidor confere o token. Há duas formas (as duas prontas desde a T-454):
   - **Local, sem chamada (padrão, `--account-verify=jwks`):** o servidor baixa as chaves públicas em
     `<URL>/auth/v1/.well-known/jwks.json` (endereço público, sem chave) e confere a assinatura, `exp`, `aud = "authenticated"`,
     `iss = <URL>/auth/v1`, `role = "authenticated"` e o `sub` (UUID). **Conferido na T-454:** o projeto assina com
     **ES256** (curva P-256) e o `Crypto` do Godot 4.7.2 confere ES256 (a assinatura do JWT é convertida para o formato DER).
     RS256 também funciona. As chaves são lidas de novo a cada 10 minutos, ou quando chega um token com chave desconhecida.
   - **Remota (`--account-verify=remote`):** `GET <URL>/auth/v1/user` com `apikey` e `Authorization: Bearer <token>`.
     Resposta 200 = token válido, com `id` e `is_anonymous`. Custa uma chamada HTTPS por login. Fica como plano B.
3. O `sub` (id) do token conferido vira o `user` de todas as chamadas `srv_*` daquela conexão. Quando o token
   expira, o cliente manda um novo e o servidor confere de novo.
4. O servidor fala com o banco usando a **chave secreta** (`sb_secret_...`, ou a antiga `service_role`). Ela fica **só no VPS**,
   numa variável de ambiente: nunca no APK, nunca no Git. O jogo usa só a **chave publicável** (`sb_publishable_...`),
   que pode ir no APK porque a RLS protege tudo.
5. Para juntar contas (o Google já tinha progresso), o servidor exige **os dois tokens**, o do convidado e o do Google,
   antes de chamar `srv_merge_accounts`. Assim ninguém junta a conta de outra pessoa.
6. Compra: o servidor confere o recibo na Google Play Developer API (pacote, produto, estado "comprado" e a conta
   ofuscada igual ao hash do `user`) e **só então** chama `srv_record_purchase`. Depois reconhece no Google e chama
   `srv_mark_purchase`. Se o reconhecimento falhar, uma tarefa repete: o Google devolve o dinheiro se a compra não for
   reconhecida em 3 dias. Os recibos com `needs_ack` pendente aparecem no índice `purchases_open_idx`.

O jogo pode ler direto do Supabase, com a chave publicável e o token, as configs públicas (manutenção e versão mínima,
mesmo antes do login), o catálogo ativo, os próprios direitos e o próprio saldo. Para **mudar** qualquer coisa, sempre passa pelo servidor.

## Servidor Godot no modo conta (T-454, etapa E2 parte 1)

**O que já existe:** o servidor dedicado sabe receber o token, conferir, carregar a conta e gravar o save no Supabase.
**Desde a T-456** o jogo tem a tela de login e manda o token (ver "Login no jogo" abaixo).

**Interruptor:** `--account=on` depois de `--`. Sem ele (o padrão), o servidor funciona exatamente como antes,
com código de jogador e perfis em JSON. Com ele:
- o `c_hello` precisa trazer o token do jogador. Quem não manda token recebe "Este servidor exige login com conta";
- o código de jogador, o nome e o perfil que o cliente manda são **ignorados**. O perfil vem do save do banco
  (`player_saves`), e o nome vem do `player_profiles`. Conta sem save começa com o perfil novo do servidor;
- o `s_welcome` leva também a conta: nome, #número, código de amigo, papel, direitos, gemas, convidado ou não;
- toda mudança de perfil feita no servidor (compra, instalação, resultado de corrida) vai para o banco com o `srv_put_save`,
  que confere o `rev`. Se outro servidor gravou no meio (`rev_conflict`), este para de gravar aquele save e avisa no console;
- o modo de teste (`dev_unlock`) é desligado à força nesse servidor, só na memória;
- conta `banned` ou `merged` é recusada. Save de um jogo mais novo ou quebrado também é recusado, para nunca ser sobrescrito.

**Variáveis de ambiente do servidor** (só na máquina do servidor; nunca no Git nem no APK):

| Variável | O que é |
| --- | --- |
| `SUPABASE_URL` | `https://<ref do projeto>.supabase.co` (Project Settings → Data API; não é segredo) |
| `SUPABASE_SECRET_KEY` | A chave **secreta** (`sb_secret_...`): Supabase → Project Settings → API Keys → Secret keys → criar/copiar |
| `SUPABASE_PUBLISHABLE_KEY` | Opcional. Só para `--account-verify=remote` (sem ela, usa a secreta) |

Faltou alguma? O servidor nem abre: escreve o que falta e sai com código 2. O console mostra
`modo conta: LIGADO (<url>, verificacao jwks, chave secreta definida)` e **nunca** mostra a chave.

**Como ligar no PC (Git Bash, na raiz do projeto):**
```
export SUPABASE_URL=https://<ref do projeto>.supabase.co
export SUPABASE_SECRET_KEY='<cole a chave secreta aqui, sem salvar em arquivo do projeto>'
godot --headless --path game -- --server --account=on
```

**Como testar:**
1. Testes sem rede (tokens válido, vencido, assinatura errada, audience errada e outros; servidor contra um Supabase
   falso): `godot --headless --path game -s res://tests/run_tests.gd -- --only=t454`.
2. Rede de ponta a ponta com um Supabase **falso** local, sem internet: `ACCOUNT=1 bash tools/net_test.sh`. Ana e Beto
   entram por token, correm e o save é gravado. O banco falso já começa com um save cheio de dinheiro e Fama (como uma
   conta `tester`), para o teste comprar as mesmas peças de sempre. Procure `T454_REDE: OK` e `NET_TEST: PASSOU`.
   Sem `ACCOUNT=1`, o teste é o de sempre.
3. Conferir o Supabase **de verdade**, só leitura (não cria usuário e não grava nada):
   `godot --headless --path game -s res://tools_dev/account_probe_t454.gd` com as duas variáveis acima.
   Deve mostrar `JWKS: HTTP 200, 1 chave(s) usavel(is) ES256` e `srv_get_account(UUID inexistente): HTTP 200 -> no_profile`.
   Com `-- --token=<access token>`, também confere um token de verdade.

**O que o Marco precisa fazer no painel antes do teste com jogador de verdade:**
1. Authentication → Sign In / Providers → **Anonymous sign-ins: ligar** (o convidado).
2. Authentication → **Manual linking: ligar** (o convidado vira conta Google depois).
3. Project Settings → API Keys → **criar uma Secret key** para o servidor e guardar fora do projeto. No VPS ela vai
   no arquivo de serviço (`Environment=` do systemd), nunca no repositório.
4. (Recomendado antes de abrir para mais gente) CAPTCHA no login anônimo.

**Código:** `game/scripts/account/` (`AccountConfig`, `JwtVerifier`, `JwkKey`, `HttpQueue`, `SupabaseApi`,
`AccountService`, `AccountProfileStore`, `ServerAccounts`). O `ServerHost` só chama `ServerAccounts.install(self)`.

## Login no jogo (T-456, etapa E2 parte 2)

**O que existe agora:** a primeira abertura do jogo pergunta "Entrar com Google" ou "Jogar como convidado" e depois faz o
cadastro (nome, personagem, cabine, caminhão inicial, cores). **Nada disso é obrigatório para jogar:** sem configuração,
sem internet ou sem resposta do Supabase, o jogo segue como convidado neste aparelho, igual a antes.

**Configuração do jogo (só a chave PUBLICÁVEL, nunca a secreta):**
1. Copie `game/data/account/client_config.example.json` para `game/data/account/client_config.json` (fica fora do Git,
   mas entra no APK e no .exe, porque o export leva todo `*.json`).
2. Preencha `url` (`https://<ref>.supabase.co`) e `publishable_key` (`sb_publishable_...`, em Project Settings → API Keys).
   No PC também dá para usar as variáveis `SUPABASE_URL` e `SUPABASE_PUBLISHABLE_KEY`. Uma chave **secreta** é recusada
   pelo jogo (aviso no console) e o login fica desligado.
3. Supabase → Authentication → **URL Configuration → Redirect URLs**: adicionar `http://127.0.0.1:47365/**` e
   `http://127.0.0.1:47366/**` (a volta do navegador para o jogo; as portas podem mudar em `callback_ports`).
4. Authentication → Sign In / Providers: **Anonymous sign-ins** ligado (convidado), **Manual linking** ligado
   (convidado → Google) e **Google** ligado (Client ID e Secret do Google Cloud, tipo "Web application", com o endereço
   `https://<ref>.supabase.co/auth/v1/callback` em "Authorized redirect URIs").
5. Rodar `docs/conta/migracoes/002_start_bodies_bau_medio.sql` (aceita o baú médio como caminhão inicial).

Conferir sem abrir o jogo: `godot --headless --path game -s res://tools_dev/account_client_probe_t456.gd` mostra se a
configuração foi lida (sem mostrar a chave). Com `-- --create-guest` cria **um** convidado de verdade e renova o token
uma vez (o convidado fica em Authentication → Users).

**Como funciona:**
- **Convidado** = usuário anônimo do Supabase, criado em segundo plano quando o jogador toca em "Jogar como convidado".
  Sem internet, tenta de novo na próxima abertura ou na próxima conexão online.
- **Google no PC** = o jogo abre o navegador na página do Supabase/Google com PKCE e espera a volta num servidorzinho
  local em `127.0.0.1` (só a própria máquina; caminho com um código aleatório). O código + o segredo PKCE viram a sessão.
- **Convidado → Google** ("Ligar ao Google" em Opções > Conta) usa o `linkIdentity` do Supabase: o id continua o mesmo.
  Se esse Google **já tem** conta no jogo, o jogo avisa e o jogador continua convidado. **Pendente (TODO E4):** a tela
  "qual progresso manter?" com `srv_merge_accounts` (precisa dos dois tokens).
- **Google no Android:** desde a T-457 é **nativo** (a janela do Google do próprio celular, sem navegador). Se o nativo
  não estiver configurado ou falhar, o jogo cai sozinho no navegador. Ver a seção "Google nativo no Android (T-457)" abaixo.
  `"off"` no arquivo de configuração desliga o botão no celular; `"browser"` força o navegador.
- **Sessão:** guardada **criptografada** em `user://account/session.dat` (senha derivada do id do aparelho + um sal
  aleatório desta instalação). O token de 1 hora é renovado sozinho 5 minutos antes de vencer, ao voltar do segundo
  plano e antes de cada conexão online. A renovação troca o refresh token (o novo é gravado na hora).
- **Antes de cada conexão online** (`Net.hello_gate`), o jogo espera no máximo 3 s pela renovação e manda o `c_hello`
  com o token **e também** o código e o perfil: o servidor com conta usa o token, o servidor sem conta usa o código.
  Protocolo continua 35.
- **Cadastro no servidor:** ao entrar num servidor com conta que diz "ainda sem cadastro", o jogo manda as escolhas pelo
  `c_action` que já existe (`account_onboard`); o servidor confere o nome (`NameRules`), chama `srv_complete_onboarding`
  e aplica personagem, cabine, caminhão e cores no perfil do servidor. Troca de nome depois: `account_rename` →
  `srv_set_display_name` (regra dos 30 dias no banco).

**Código:** `game/scripts/account/client/` (`AuthClientConfig`, `AuthSession`, `SessionStore`, `SupabaseAuth`, `Pkce`,
`OAuthLoopback`, `GoogleLogin`, `AccountState`, `AccountServerSync`), `game/scripts/account/` (`NameRules`,
`OnboardingChoice`, `AccountActions`), autoload `Account` (`game/scripts/autoload/account.gd`) e telas em
`game/scripts/ui/account/`. Testes: `-- --only=t456`.

## Google nativo no Android (T-457)

**Nome do pacote:** `com.gdm.chromedynasty` (decidido pelo Marco em 2026-11-17; estúdio GameDev.M / GDM). Ele não muda
depois do primeiro envio ao Google Play. **Atenção:** para o Android é OUTRO app. O APK antigo (`com.marco.kaidobakuso`)
continua instalado ao lado, e o save local dele não passa sozinho para o novo.

**Como funciona:** o botão "Entrar com Google" (ou "Ligar ao Google") abre a janela de contas do Google do celular
(Credential Manager). O Google devolve um **ID token**, que o jogo troca no Supabase (`POST /auth/v1/token?grant_type=id_token`).
Para o convidado, a troca vai com `link_identity` e o token do convidado, e o id continua o mesmo.
- **Nonce:** o jogo sorteia um nonce aleatório e manda ao Google só o SHA-256 dele (em hexadecimal). O Google grava esse
  valor dentro do token, e o Supabase recebe o nonce **original** e confere. Assim um token roubado não serve para outra sessão.
- **Volta ao navegador:** sem o Web Client ID no `client_config.json`, num APK sem o plugin, sem conta Google no
  celular, com SHA-1 ou pacote errado no Google Cloud, ou se o Supabase recusar o token, o jogo abre o navegador (o caminho da
  T-456) na mesma hora. Cancelar a janela do Google **não** abre o navegador. Sem internet, aparece o aviso de offline.
  O motivo da volta sai no logcat: `GOOGLE_NATIVE: <motivo> -> usando o navegador` (`adb logcat -s godot`).
- **Login nunca obrigatório:** "Jogar como convidado" continua funcionando sempre.

**O que precisa estar configurado (uma vez):**
1. **Google Cloud → APIs e serviços → Credenciais**, no MESMO projeto do Client ID Web:
   - Client ID do tipo **Android** com o pacote **`com.gdm.chromedynasty`** e a impressão **SHA-1 da chave que assina o APK**.
     Hoje o APK de teste é assinado pela chave de debug deste PC (`%APPDATA%\Godot\keystores\debug.keystore`):
     **SHA-1 `1D:CB:6A:65:B8:5A:15:96:2B:CA:4B:09:90:EB:1D:2C:DA:03:67:06`**. Não existe chave de release ainda.
     Quando existir (ou quando o Google Play assinar o app), crie **mais um** Client ID Android com o mesmo pacote e o
     SHA-1 novo (no Play: Play Console → Integridade do app → certificado da chave de assinatura do app). Um Client ID
     Android por SHA-1.
   - Tela de consentimento OAuth: se estiver em "Teste", só as contas da lista de **usuários de teste** conseguem entrar.
2. **`game/data/account/client_config.json`** (fora do Git): `"google_web_client_id": "<número>-<código>.apps.googleusercontent.com"`,
   o Client ID do tipo **Web** (o mesmo que está no Supabase). Não é segredo. **Nunca** coloque ali o "Client secret".
   `"android_google": "native"` é o padrão.
3. **Supabase → Authentication → Sign In / Providers → Google:** o Client ID Web precisa estar no campo "Client IDs"
   (o token do celular vem com esse Client ID). "Skip nonce checks" deve ficar **desligado**.

**Peças:**
- Plugin Android próprio, em Java: `android_plugins/gdm_google_sign_in/` (Credential Manager 1.5.0 + googleid 1.1.1).
  Compilar de novo (só se o Java mudar): `bash tools/build_google_signin_plugin.sh`, que copia o `.aar` para
  `game/addons/gdm_google_sign_in/bin/`.
- `game/addons/gdm_google_sign_in/` (plugin do editor, ligado no `project.godot`) põe o `.aar` e as bibliotecas no APK.
  Por isso a exportação Android agora usa o **Gradle** (`use_gradle_build=true`, Min SDK 26, Target SDK 36, só arm64).
- Lado do jogo: `GoogleNative` (`game/scripts/account/client/google_native.gd`, a ponte) e `GoogleLogin` (escolhe nativo ou
  navegador). Testes sem celular: `-- --only=t457` (plugin falso com os mesmos sinais).
- Pesquisa (2026-11-17): os plugins prontos que existem (NiqueWrld/GodotGoogleSignIn, zt-pawer/GodotGoogleSignIn) não
  aceitam nonce e não têm versão publicada; o de Rust (hqf-godot-google-signin) exige outra linguagem e compilador. O
  nosso tem ~200 linhas, faz só o necessário e fica no repositório.

## Fluxos principais

- **Primeira abertura (convidado):** login anônimo → o gatilho cria o perfil "Jogador #NNNN" → o jogador escolhe nome,
  personagem, cabine e cores → o servidor chama `srv_complete_onboarding`.
- **Ligar ao Google:** `linkIdentity` com o Google. Se der certo, a conta é a mesma e nada muda no banco.
  Se o Google **já tem** conta no jogo, o Supabase recusa (a identidade já existe). Aí o jogo entra com o Google,
  mostra "qual progresso manter?" e o servidor chama `srv_merge_accounts` com os dois tokens conferidos.
  O nome exato do erro e o jeito de ligar com o token nativo do Android ficam para conferir na E1/E4.
- **Compra:** Google Play → recibo → servidor confere no Google → `srv_record_purchase` → reconhece → `srv_mark_purchase`.
- **Estorno:** a consulta periódica (ou o aviso em tempo real) → `srv_revoke_purchase`. A cabine volta para a padrão na próxima conexão.
- **Exclusão (T-542):** o jogador toca em Opções > Conta > "Excluir conta" → o jogo chama `request_account_deletion('app')`
  com o token dele → o perfil fica `deletion_pending` → depois do prazo (`account.deletion.grace_days`, 7 dias, aprovado
  pelo Marco em 2026-11-17) a **rotina do banco** (`migracoes/003_apagar_contas_7_dias.sql`, de hora em hora pelo pg_cron)
  marca o pedido com `srv_mark_deletion_done` e apaga o usuário de `auth.users`. Passo a passo na seção "Exclusão automática". As compras ficam guardadas **sem dono** (`user_id` vazio),
  por causa do registro fiscal. O prazo legal de guarda ainda precisa ser conferido com um contador.
- **Perfis de teste de hoje:** cada um vira uma conta. O código de jogador antigo vai em `legacy_player_code`
  (é o mesmo formato, então pode virar também o `friend_code`), o JSON vai por `srv_put_save` e o papel vira
  `tester` por `srv_set_role`. Isso é tarefa da etapa E2.

## Exclusão automática (T-542): como aplicar no Supabase

O botão "Excluir conta" do jogo só **registra** o pedido. Quem apaga depois de 7 dias é uma função do próprio banco,
chamada sozinha pelo **pg_cron** (o "agendador de tarefas" do PostgreSQL). Nada disso foi rodado no seu projeto: aplique assim.

1. **Ligar o agendador:** painel do Supabase → seu projeto → **Integrations** → **Cron** → **Enable** (liga a extensão
   `pg_cron`). Se não aparecer o botão, veja o plano B abaixo.
2. **Criar a rotina:** **SQL Editor** → **New query** → cole o arquivo inteiro `docs/conta/migracoes/003_apagar_contas_7_dias.sql`
   → **Run**. O certo é "Success" e o aviso `T-542: rotina agendada`.
3. **Conferir que o job existe:** no SQL Editor, rode
   `select jobid, jobname, schedule, active from cron.job;` → deve aparecer `apagar-contas-7-dias`, `17 * * * *`, `true`
   (e `limpar-historico-cron`). Também dá para ver em **Integrations → Cron → Jobs**.
4. **Testar com uma conta de teste** (nunca com a sua):
   - no jogo (PC), jogue como convidado com internet, abra Opções > Conta, toque em **Excluir conta** duas vezes (tampa +
     confirmação) e anote o **código de amigo** que aparece;
   - no SQL Editor: `select request_id, status, requested_at from public.account_deletion_requests order by request_id desc limit 3;`
     → o pedido aparece `pending`;
   - para não esperar 7 dias, "envelheça" só esse pedido (troque o número):
     `update public.account_deletion_requests set requested_at = now() - interval '8 days' where request_id = 123 and status = 'pending';`
   - rode a rotina na hora: `select private.purge_deleted_accounts();` → `{"ok": true, "deleted": 1, ...}`;
   - confira: o pedido ficou `done` e com `user_id` vazio, e `select count(*) from public.player_profiles where friend_code = 'CODIGO';` dá 0.
   - Depois de uma hora cheia, `select status, return_message, start_time from cron.job_run_details order by start_time desc limit 3;`
     mostra a rodada automática com `succeeded`.
5. **Plano B (sem pg_cron):** a migração cria as funções mesmo assim. Use `docs/conta/roteiro_exclusao_manual.sql`
   (passos 1 a 5) **todo dia em que houver pedido pendente**: uma vez por semana deixaria a conta esperar até 14 dias, e a
   política promete "até 7".

Notas:
- **pg_cron no plano grátis:** a documentação oficial do Supabase (Cron, "Install") manda ligar pelo painel e **não cita
  restrição de plano**; guias de terceiros dizem que vale em todos os planos. Não conferi no seu projeto: o passo 1 tira a dúvida.
- **Projeto pausado:** o plano grátis pausa o projeto depois de 1 semana sem uso; pausado, o banco (e o cron) não roda. Ao
  voltar, a primeira rodada apaga tudo o que venceu no meio.
- **Pedido por e-mail:** o roteiro manual traz o `insert` que registra o pedido pelo código de amigo; a rotina apaga depois.
- O histórico do cron (`cron.job_run_details`) não se apaga sozinho: o job `limpar-historico-cron` limpa o que passa de 30 dias.

## Dados iniciais (seed)

- **Produtos, todos DESLIGADOS (`active = false`) e com o preço "a_confirmar" pelo Marco:**
  - cabine americana: R$ 9,99;
  - pacote de pinturas: R$ 4,99;
  - pacote de buzinas: R$ 2,99;
  - 100 gemas: R$ 4,99.
  - A americana só deve ser ligada depois da licença do Kenworth (T-115) e da auditoria de encaixe (E6b).
- **O baú pequeno (`leve`) é grátis e é o caminhão inicial** (`onboarding.defaults`). Carroceria nunca é vendida.
- **`store.enabled = false`:** a loja nasce fechada.
- **`economy.flags`:** cópia dos 6 interruptores de `game/data/economy/flags.tres`, todos desligados. Próximo passo: o servidor
  online passa a ler daqui. Hoje o jogo não lê.

Para mudar uma config: **Table Editor → game_config →** editar o `value`.

## Limites e cuidados

- **Não foi rodado num banco de verdade.** A sintaxe foi conferida com o analisador oficial do PostgreSQL (libpg_query,
  via `pglast`), incluindo todas as funções. Permissões do Supabase só aparecem ao aplicar, por exemplo o gatilho em
  `auth.users`, que o Supabase ainda permite criar. Se der erro, ele aparece na hora e nada fica pela metade.
- **Rodar de novo não altera tabela que já existe.** Coluna nova no futuro = um arquivo de migração novo
  (`docs/conta/migracoes/002_...sql`), não uma edição deste.
- **Plano grátis do Supabase:** o projeto é pausado depois de uma semana sem uso e não tem backup com volta no tempo.
  Antes de vender, o plano pago entra na conta. Conferir o preço atual.
- **Convidados abandonados:** a documentação do Supabase sugere apagar usuários anônimos antigos. **Não rodar isso
  às cegas:** aqui o convidado é um jogador de verdade, com save. Uma regra própria fica para depois (exemplo: sem save
  e sem compra há 90 dias).
- **Filtro de palavrões e lista de letras do nome:** ficam no servidor Godot. O banco só barra o tamanho e os caracteres perigosos.
- **`public_players` devolve todos** os jogadores que terminaram o cadastro. Quando crescer, paginar ou criar um ranking de verdade.
- **Chaves:** a chave secreta e a senha do banco ficam fora do Git (como o `.chaves.env`). Se a chave secreta vazar,
  é só girar no painel (Settings → API Keys).
- **O jogo já faz login (T-456)** e o servidor já sabe usar a conta (T-454, desligado por padrão). Faltam a tela
  "qual progresso manter?" e as etapas E6 e E7 do plano. O Google nativo no Android foi feito na T-457 (falta testar no celular).

> **Atenção (T-520):** o jogo ainda não envia CAPTCHA; se ligar, o convidado e o login com Google no celular param de funcionar. Deixe desligado até existir suporte no jogo.
