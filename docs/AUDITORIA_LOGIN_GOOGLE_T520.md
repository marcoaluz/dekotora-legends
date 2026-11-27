# Auditoria: qualquer pessoa consegue entrar com a conta Google? (T-520, 2026-11-27)

Pergunta do Marco: "verifica para mim se qualquer pessoa vai conseguir autenticar com conta Google".
Fiz só leitura e testes que não mudam nada: código, documentos, o APK mais novo em `builds/`, os testes do jogo e
três consultas públicas ao Supabase e ao Google (sem login, sem criar usuário). Não mexi em código, chaves nem painéis.
IDs aparecem só pelo final (o Web Client ID termina em `...84ap`).

## 1. Veredito

**Depende.** O código e o APK estão montados do jeito certo, e a parte que eu consigo ver de fora (Supabase e Google)
responde certo. Mas:

1. **O login com Google nunca foi testado de verdade**, nem no PC nem no celular. Não achei nenhum registro de um
   login com Google que tenha dado certo. Os testes automáticos usam um Supabase falso.
2. Três coisas só dá para ver nos painéis, e qualquer uma delas pode barrar gente: o **status da tela de consentimento**
   do Google (Teste ou Produção), o **SHA-1 cadastrado no Client ID Android** e as **Redirect URLs** do Supabase.
3. **Na versão da Google Play, hoje o login nativo falharia para todo mundo.** O Google assina o app da loja com outra
   chave, e o SHA-1 dela ainda não existe no Google Cloud. Ainda não há chave de release nem AAB, então isso só vale
   quando você subir o jogo para a loja.

Resumo: para quem instala o **APK que eu gero** (assinado neste PC), a chance é boa, desde que os itens da lista da
seção 5 estejam certos e o teste da seção 6 passe com uma conta de **outra pessoa**. Para a **versão da loja**,
faltam os passos P1 e P2.

## 2. Como funciona hoje

| Situação | O que acontece |
| --- | --- |
| **Android, "Entrar com Google"** | Abre a janela de contas do próprio celular (Credential Manager), pelo nosso plugin `GdmGoogleSignIn`. O Google devolve um **ID token** com o nonce (o Google recebe o SHA-256 do nonce, o Supabase recebe o nonce original). O jogo troca esse token no Supabase (`/auth/v1/token?grant_type=id_token`). Se o jogador já era convidado, o token vai com `link_identity` e o id da conta continua o mesmo. |
| **Android, se o nativo falhar** | O jogo abre o **navegador** sozinho (o mesmo caminho do PC). Isso acontece sem Web Client ID, num APK sem o plugin, sem conta Google no celular, com SHA-1 ou pacote errado, ou quando o Supabase recusa o token. O motivo aparece no logcat: `GOOGLE_NATIVE: <motivo> -> usando o navegador`. Se o jogador fechar a janela, não abre nada (é cancelamento, não falha). |
| **PC (Windows)** | Sempre pelo navegador: abre a página do Supabase, que leva ao Google (com PKCE). Depois o navegador volta para `http://127.0.0.1:47365` (ou `47366`), um servidorzinho que só a própria máquina enxerga. Espera no máximo 5 minutos. |
| **Sem login** | "Jogar como convidado" sempre funciona. Com o Supabase configurado, o convidado vira um usuário anônimo do Supabase, em segundo plano. Sem internet ou sem configuração, o jogo segue como convidado só neste aparelho. O login nunca é obrigatório. |
| **Servidor online** | O servidor dos amigos está com `--account=on` **desligado**. Quem não entrou com Google continua jogando online como antes. |

Peças no código: `game/scripts/account/client/` (`google_login.gd`, `google_native.gd`, `supabase_auth.gd`,
`auth_client_config.gd`, `oauth_loopback.gd`, `pkce.gd`), `game/scripts/autoload/account.gd`,
`game/scripts/ui/account/welcome_screen.gd`, `android_plugins/gdm_google_sign_in/` (Java),
`game/addons/gdm_google_sign_in/` (plugin de exportação).

## 3. O que conferi e está certo (com prova)

| Item | Como conferi | Resultado |
| --- | --- | --- |
| **Plugin dentro do APK**, mesmo com `addons/gdm_google_sign_in/*` no filtro de exclusão | APK mais novo `builds/chrome-dynasty-teste-2026-11-18-t460.apk`: classe `com/gdm/googlesignin/GdmGoogleSignIn` e `GetGoogleIdOption` no `classes.dex`; no manifesto, `org.godotengine.plugin.v2.GdmGoogleSignIn` e as peças do Credential Manager/Play Services. O APK final de 17/11 tem as mesmas entradas. | **OK.** O filtro só tira a pasta do pacote de dados (`.pck`). O `.aar` entra por outro caminho: o `export_plugin.gd` (ligado em `[editor_plugins]`) entrega o `.aar` e as bibliotecas ao **Gradle** (`_get_android_libraries` e `_get_android_dependencies`), e isso vale para o build de debug e de release. No Windows e no servidor o plugin não existe, como deve ser. |
| **Pacote** | `aapt2 dump badging` | `com.gdm.chromedynasty`, min SDK 26, alvo 36, arm64, permissão INTERNET. **OK** |
| **Assinatura do APK** | `apksigner verify --print-certs` | `CN=Android Debug`, **SHA-1 `1D:CB:6A:65:B8:5A:15:96:2B:CA:4B:09:90:EB:1D:2C:DA:03:67:06`**, igual ao documentado para o Client ID Android. **OK** (o que está no painel do Google só você confere: G5) |
| **`client_config.json` dentro do APK** | Comparei o arquivo do APK com o do PC | Os dois são idênticos. URL `https://...supabase.co`, chave **publicável** (`sb_publishable_`, nenhuma secreta), `android_google = native`, Web Client ID em formato válido (final `...84ap`), portas 47365/47366. O arquivo fica fora do Git (`.gitignore`). **OK** |
| **Supabase no ar e provedores** | `GET /auth/v1/settings` (endereço público, com a chave publicável) | HTTP 200: projeto **ativo**, **Google ligado**, **convidado (anônimo) ligado**, cadastro de novos usuários **liberado**. O provedor **Email** também está ligado (o jogo não usa; ver S5). **OK** |
| **Web Client ID igual no jogo e no Supabase** | `GET /auth/v1/authorize?provider=google` (não segui o login) | O Supabase manda para `accounts.google.com` com o mesmo Client ID do jogo (`...84ap`). Portanto o Web Client ID está na lista "Client IDs" do Supabase, e o token do celular (que vem com esse ID) será aceito. **OK** |
| **Escopos** | Mesmo endereço; código do plugin | O navegador pede só `email profile`. O nativo (`GetGoogleIdOption`) pede só o login básico (openid, email, perfil). Nenhum escopo sensível, então **não precisa de verificação do Google**. **OK** |
| **Google aceita o Client ID Web e a volta para o Supabase** | Segui um passo: o endereço do Google | O Google respondeu com a página de login normal (`/v3/signin/identifier`), sem `invalid_client` nem `redirect_uri_mismatch`. O Client ID Web existe e o `https://<ref>.supabase.co/auth/v1/callback` está autorizado. **OK** |
| **Nonce** | Código (`google_native.gd`, `supabase_auth.gd`, Java) | Nonce aleatório de 32 bytes. O Google recebe o SHA-256 em hexadecimal, o Supabase recebe o nonce original. É o formato que o Supabase confere. **OK** (desde que "Skip nonce checks" fique desligado: S1) |
| **Testes do jogo** | `--only=t457` e `--only=t456` | 8/8 e 19/19 passando. |
| **Código mudou depois do APK?** | `git log` nas pastas de login | Nada no fluxo de login. Mudaram só os filtros de exportação (T-506, T-515), as telas de cadastro e o VIP do servidor. |
| **E-mail** | Google + Supabase | O Google manda o e-mail já verificado dentro do token, e o Supabase não envia e-mail nenhum nesse fluxo. **Os limites de envio de e-mail do Supabase não afetam o login com Google.** |

## 4. O que pode barrar pessoas (do mais grave ao mais leve)

| # | Risco | Quem fica de fora | Como resolver |
| --- | --- | --- | --- |
| R1 | **Nunca testado de verdade.** Nenhum login com Google registrado, nem no PC nem no celular. | Pode ser todo mundo, se faltar alguma configuração. | Os testes da seção 6, com a sua conta **e com a conta de outra pessoa**. S6 mostra se já existe algum usuário Google. |
| R2 | **Versão da Google Play: SHA-1 da chave de assinatura do app (Play App Signing) não cadastrado.** O Google reassina o app da loja com uma chave dele, de outro SHA-1. O mesmo vale para a chave de upload e para o "Compartilhamento interno de apps". Hoje não existe chave de release nem AAB. | **Todo mundo que baixar pela loja.** A janela nativa falha e o jogo cai no navegador, que no celular é frágil (R4). | P1 e P2: um Client ID Android a mais **para cada SHA-1** (mesmo pacote, mesmo projeto do Google Cloud). |
| R3 | **Tela de consentimento em "Teste".** Regra antiga: só os "usuários de teste" (no máximo 100) entram. Regra atual do Google para apps que pedem só o login básico (nosso caso): qualquer pessoa entra, mas vê um aviso de que o app está em teste. Não sei qual dos dois está no seu painel, nem como a janela nativa trata o aviso. | Pode ser **todo mundo fora da lista de teste**, ou eles entram com um aviso estranho. | G2: **publicar em Produção**. Com só escopos básicos, isso **não pede verificação** e é imediato. O "token expira em 7 dias" do modo Teste **não afeta** este jogo: ele vale para quem pede escopos além do básico e para o token do Google, e quem guarda a sessão aqui é o Supabase. |
| R4 | **Navegador como plano B no Android.** Depende das Redirect URLs (S3), de o Android não fechar o jogo em segundo plano (celular com pouca memória fecha) e de o jogador voltar ao jogo sozinho depois de entrar. Nunca foi testado no celular. | Quem cair no plano B (sem Google Play Services, SHA-1 errado, versão da loja sem P1). | Tratar o nativo como o caminho principal e garantir G5/P1. Se o Redirect URL faltar, o navegador vai para a "Site URL" e o jogo espera 5 minutos até dar "O login demorou demais". |
| R5 | **Redirect URLs do Supabase** sem `http://127.0.0.1:47365/**` e `http://127.0.0.1:47366/**`. | **Todo mundo no PC** (e o plano B do Android). | S3. |
| R6 | **Plano grátis do Supabase.** O projeto é pausado depois de 7 dias com pouca atividade. Pausado, o login e o convidado online param para todos (o jogo segue offline e mostra "Não deu certo (http_...)"). Limite de 50 mil usuários ativos por mês, e os convidados contam. | Todo mundo, enquanto estiver pausado. | S7: entrar no painel de vez em quando, ou ir para o plano Pro antes de abrir ao público. Hoje (27/11) o projeto respondeu: está ativo. |
| R7 | **CAPTCHA.** O guia `docs/conta/README.md` recomenda ligar o CAPTCHA (Turnstile), mas **o jogo não envia CAPTCHA**. Ligado, ele barra o convidado e também o login com token do Google. | Todo mundo (mensagem "A conta online pediu uma verificação extra"). | S4: **deixar desligado** até o jogo ganhar suporte. |
| R8 | **Celulares sem Google Play Services** (Huawei mais novos, alguns aparelhos chineses, Amazon Fire). | Esses aparelhos: sem janela nativa, cai no navegador (R4). | Nada a fazer no painel. Convidado sempre funciona. |
| R9 | **Contas de criança (Family Link).** O Google pode barrar, conforme a configuração dos pais. O jogo é 13+, mas a tela de idade (TERMOS_LEGAIS) ainda não existe. | Menores com conta supervisionada. | Decisão já registrada (T-491). A tela de idade é tarefa futura. |
| R10 | **Chave de debug é deste PC.** Um APK gerado em outro PC tem outro SHA-1. | Quem instalar um APK feito fora deste PC. | Gerar sempre aqui, ou cadastrar o SHA-1 do outro PC. |
| R11 | **Sem internet:** a janela nativa pode falhar e o jogo abrir o navegador em vez de dizer "Sem internet". | Ninguém fica preso (dá para cancelar), mas confunde. | Melhoria futura de código (não mexi). |
| R12 | **Versão Windows desatualizada:** o `builds/dekotora.exe` é de 21/10, anterior ao login. | Quem jogar com esse .exe não tem login. | Exportar um .exe novo **com o `client_config.json` presente** (ele está fora do Git; uma cópia limpa precisa receber o arquivo, como o `export_apk_clean.sh` já faz no Android). |

**Não barram o login, mas barram a publicação na Play** (registro aqui para não esquecer, detalhes em `docs/TERMOS_LEGAIS.md`):
- Política de privacidade com **endereço público**: a de hoje (`docs/POLITICA_PRIVACIDADE.md`) está desatualizada ("sem cadastro, sem e-mail") e não está publicada no site.
- **Excluir conta dentro do jogo e por um link na web**: o jogo cria contas e ainda não tem esse botão.
- Formulário "Segurança dos dados": declarar o **e-mail** (o Supabase guarda o e-mail da conta Google em `auth.users`).
- [A CONFERIR] o APK tem ~387 MB. A Play limita o tamanho do pacote base do AAB (hoje cerca de 200 MB comprimidos), e o resto teria de ir pelo Play Asset Delivery.

## 5. Lista de conferência (o que só você vê nos painéis)

### Supabase (supabase.com → entrar → abrir o projeto do jogo)

- [ ] **S1. Provedor Google.** Menu da esquerda **Authentication** → **Sign In / Providers** → **Google**. Deve estar:
  **Enable Sign in with Google** = ligado; em **Client IDs**, o Client ID **Web** (termina em `...84ap.apps.googleusercontent.com`;
  se houver mais de um separado por vírgula, tudo bem); **Client Secret (for OAuth)** preenchido; **Skip nonce checks** =
  **desligado**. Clique em **Save** só se mudou algo. (Que o Google está ligado e o Client ID Web está ali, eu já confirmei de fora.)
- [ ] **S2. Convidado e ligação.** Em **Authentication** → **Sign In / Providers**, no topo, **Allow anonymous sign-ins** =
  ligado (confirmei de fora); **Allow new users to sign up** = ligado (confirmei de fora); **Allow manual linking** = ligado
  (não dá para ver de fora; sem ele, "Ligar ao Google" do convidado falha com "ainda não permite ligar").
- [ ] **S3. Volta do navegador.** **Authentication** → **URL Configuration** → **Redirect URLs**. Devem existir as duas linhas:
  `http://127.0.0.1:47365/**` e `http://127.0.0.1:47366/**`. Se faltar: **Add URL**, cole, **Save**.
- [ ] **S4. CAPTCHA desligado.** **Authentication** → **Attack Protection** (ou "Bot and Abuse Protection") → **Enable CAPTCHA
  protection** = **desligado**.
- [ ] **S5. (Opcional) Email.** **Sign In / Providers** → **Email**: pode desligar, porque o jogo não usa e-mail e senha.
- [ ] **S6. Alguém já entrou com Google?** **Authentication** → **Users**. Na coluna **Provider** (ou no filtro), procure `google`.
  Se não tem nenhum, o login com Google nunca deu certo até hoje.
- [ ] **S7. Plano.** Engrenagem **Project Settings** (ou a organização) → **Billing**: veja se é **Free**. Se for, o projeto pausa
  depois de 7 dias com pouco uso: antes de abrir para o público, pense no plano Pro (US$ 25/mês, conferir o preço do dia).

### Google Cloud (console.cloud.google.com → escolher o projeto no seletor do topo)

O menu pode estar com o nome novo **"Google Auth Platform"** (páginas Visão geral, Branding/Identidade visual, Público-alvo,
Clientes, Acesso a dados) ou com o antigo **"APIs e serviços → Tela de permissão OAuth / Credenciais"**. Os passos são os mesmos.

- [ ] **G1. Projeto certo.** Em **Clientes** (ou **Credenciais**), ache o cliente do tipo **Aplicativo da Web** cujo ID termina em
  `...84ap.apps.googleusercontent.com`. É neste **mesmo projeto** que precisa estar o cliente Android (G5).
- [ ] **G2. Status de publicação.** **Público-alvo** (ou **Tela de permissão OAuth**). Deve estar **Tipo de usuário: Externo** e
  **Status de publicação: Em produção**. Se estiver **Em teste**: clique em **Publicar app** e confirme. Com só os escopos básicos,
  **não abre processo de verificação** (se a tela pedir verificação, pare e me mande um print: quer dizer que há escopo a mais, veja G3).
- [ ] **G3. Escopos.** **Acesso a dados** (ou "Escopos" na tela de permissão): só podem aparecer `openid`,
  `.../auth/userinfo.email` e `.../auth/userinfo.profile`. Se houver outro, remova e salve.
- [ ] **G4. Identidade visual.** **Branding** (ou a primeira página da tela de permissão): **Nome do app** "Chrome Dynasty",
  **E-mail para suporte do usuário** preenchido, **Domínios autorizados** com `<ref do projeto>.supabase.co` (o mesmo do endereço
  do Supabase). Página inicial, política de privacidade e termos: deixe em branco até ter as páginas publicadas. Sem a verificação
  da marca, o Google não mostra o nome nem o logo, e no navegador aparece "continuar para ...supabase.co". **Não envie logo** agora:
  ele exige a verificação da marca (2 a 3 dias úteis, com site e política publicados).
- [ ] **G5. Cliente Android.** Em **Clientes**, abra o(s) do tipo **Android**. Deve haver um com **Nome do pacote**
  `com.gdm.chromedynasty` (exatamente assim) e **Impressão digital do certificado SHA-1**
  `1D:CB:6A:65:B8:5A:15:96:2B:CA:4B:09:90:EB:1D:2C:DA:03:67:06`. Se o pacote for o antigo (`com.marco.kaidobakuso`) ou o SHA-1
  for outro: **Criar cliente** → tipo **Android** → preencha os dois → **Criar**. (Para o cliente Android não se copia nada para o jogo.)
- [ ] **G6. Cliente Web.** No cliente **Aplicativo da Web** (`...84ap`): em **URIs de redirecionamento autorizados** está
  `https://<ref do projeto>.supabase.co/auth/v1/callback`. (Já confirmei de fora que o Google aceita; é só para você saber onde fica.)

### Google Play Console (só quando criar o app na loja)

- [ ] **P1. SHA-1 da loja.** play.google.com/console → o app → **Testar e lançar** → **Configuração** → **Integridade do app** →
  aba **Assinatura de apps**. Copie o **SHA-1** de **"Certificado da chave de assinatura do app"** e o de
  **"Certificado da chave de upload"**. Para **cada um**, crie no Google Cloud (G5) **mais um** cliente **Android** com o
  pacote `com.gdm.chromedynasty` e esse SHA-1. Um cliente por SHA-1. **Sem isso, o login nativo falha para todos na versão da loja.**
- [ ] **P2. Compartilhamento interno.** Se usar **Compartilhamento interno de apps**, a mesma página mostra outro certificado:
  crie mais um cliente Android com ele também.
- [ ] **P3. Antes de publicar:** política de privacidade publicada (URL), botão "Excluir conta" no jogo e link na web, formulário de
  Segurança dos dados com o e-mail, teste fechado com 12 testadores por 14 dias (conta pessoal). Ver `docs/TERMOS_LEGAIS.md`.

## 6. Ordem para você fazer

1. **Supabase S1 a S4 e S6** (uns 5 minutos). Anote o que estava diferente.
2. **Google Cloud G1 a G5**, com destaque para **G2 (publicar em Produção)** e **G5 (pacote + SHA-1)**.
3. **Teste no PC:** abra o projeto no Godot e aperte **F5** (ou rode `godot --path game -- --onboarding` para ver as telas de
   entrada sem mexer no seu perfil). Toque em **Entrar com Google** (ou **Opções > Conta > Ligar ao Google**, se o cadastro já
   está feito). O navegador abre, você escolhe a conta e aparece a página "pode voltar ao jogo". No jogo deve aparecer
   **"Conta Google ligada."**. Se esperar 5 minutos e aparecer "O login demorou demais", é S3.
4. **Teste no celular com a SUA conta:** instale `builds/chrome-dynasty-final-2026-11-17-gdm.apk` (ou peça um APK novo). Toque em
   **Entrar com Google**: deve subir a **janela de contas do Android, sem navegador**. Se abrir o navegador, ligue o cabo e rode
   `D:\DEV\android-tools\sdk\platform-tools\adb.exe logcat -s godot` e me mande a linha `GOOGLE_NATIVE: ...`.
5. **Teste com a conta de OUTRA pessoa** (um amigo, ou uma conta Gmail nova que **nunca** esteve em "Usuários de teste").
   **Este é o teste que responde à sua pergunta.** Passou sem aviso de "app em teste" = qualquer pessoa com celular Android
   com Google Play e com o APK gerado neste PC consegue entrar.
6. Volte em **S6**: as contas dos testes 3 a 5 devem aparecer com provedor `google`.
7. **Só quando for para a loja:** chave de release, AAB, P1, P2, P3, e repetir o teste 5 com o app baixado da Play (teste interno).

## 7. O que o jogador vê quando dá errado

| Situação | Mensagem (pt-BR) |
| --- | --- |
| APK sem `client_config.json` | Botão do Google cinza + "Login com Google indisponível nesta versão. Jogue como convidado." |
| Sem internet (o Supabase não responde) | "Sem internet. Jogue como convidado e ligue ao Google depois (Opções > Conta)." |
| Fechou a janela do Google | "Login cancelado." |
| Navegador não voltou em 5 min (geralmente S3) | "O login demorou demais. Toque de novo para repetir." |
| Google recusou no navegador (app em teste e conta fora da lista, por exemplo) | "O Google não autorizou o login." |
| Esse Google já tem conta no jogo (ao ligar o convidado) | "Esta conta Google já tem progresso no jogo. Juntar as duas contas chega numa próxima versão; por enquanto você continua como convidado." |
| Manual linking desligado | "A conta online ainda não permite ligar o convidado ao Google." |
| CAPTCHA ligado | "A conta online pediu uma verificação extra. Tente mais tarde." |
| Muitas tentativas (limite do Supabase por IP) | "Muitas tentativas. Espere um pouco antes de repetir." |
| Sessão vencida | "Sua sessão expirou. Entre de novo com o Google." |
| Projeto pausado ou outro erro | "Não deu certo (<código>). Toque de novo para repetir." |

Em todos os casos, "Jogar como convidado" continua funcionando e o progresso fica no aparelho.

## 8. O que não deu para verificar daqui

- Os painéis do Google Cloud, do Supabase e da Play Console. Nesta sessão não há ferramenta (MCP) do Supabase disponível;
  usei só os endereços públicos do Supabase com a chave publicável do jogo, que já vai dentro do APK.
- Efeito colateral: as duas consultas a `/auth/v1/authorize` podem ter deixado registros temporários de "início de login" no
  Supabase, que vencem sozinhos. Não criei nenhum usuário.
- O comportamento real da janela nativa com o app em "Teste" e uma conta fora da lista: só o teste 5 responde.

## Fontes (consultadas em 2026-11-27)

- Google, visão geral de prontidão para produção do OAuth (Teste x Produção, escopos básicos, limite de 100, marca):
  https://developers.google.com/identity/protocols/oauth2/production-readiness/overview
- Google, verificação da marca: https://developers.google.com/identity/verification/authentication-verification
- Google, envio para verificação: https://support.google.com/cloud/answer/13461325
- Supabase, pausa de projetos do plano grátis: https://supabase.com/docs/guides/platform/free-plan-pausing
- Supabase, preços (50 mil MAU no grátis): https://supabase.com/pricing
