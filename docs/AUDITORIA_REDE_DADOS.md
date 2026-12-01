# Auditoria de rede e dados para a Google Play (T-568, 2026-12-01)

> **Só relatório.** Nenhum código do jogo, do servidor, do site ou de `docs/legal/` foi mudado.
> Base conferida: commit `26688d3d` (main), AAB `builds/play/chrome-dynasty-demo-v1-5845de38.aab` (0.1.0-demo,
> versionCode 1, protocolo 38) e o relatório dele (`builds/play/chrome-dynasty-demo-v1-5845de38.txt`).
> Cada afirmação traz `arquivo:linha` ou o comando usado. Quando algo não foi conferido, está escrito **"não conferido"**.
> Não abri a chave de envio, o `client_config.json`, o APPDATA do jogo nem o banco do Supabase (nenhuma consulta ao projeto real).

## Resumo

| # | Item | Nota | Em uma linha |
| --- | --- | --- | --- |
| 1 | Criptografia em trânsito | ⚠️ | Login e Supabase usam HTTPS com certificado. **A corrida online (ENet/UDP) não tem criptografia nenhuma**: nome, código de jogador e perfil vão às claras |
| 2 | Contas | ⚠️ | Dois sistemas: **código de jogador** (vale como senha) no servidor de corrida, e **conta Supabase** (convidado anônimo ou Google, sem senha nossa). Não existe SQLite: o servidor guarda **um JSON por código**; o Supabase guarda em PostgreSQL. **Achado grave: o servidor manda o código de jogador de cada um para todos da sala** |
| 3 | Exclusão de conta | ❌ | Página web existe (pedido por e-mail). **Não há botão no jogo** (T-542) e **ninguém apaga de fato** depois do prazo: a função do banco registra o pedido, mas não existe rotina que apague o usuário |
| 4 | SDKs e Segurança dos dados | ⚠️ | Só um SDK de terceiros: **login do Google** (Credential Manager + Play services auth). Sem anúncios, análise, falhas ou cobrança no AAB. Tabela do formulário pronta (seção 4.3); a resposta "criptografado em trânsito" hoje é **Não** |
| 5 | Chat | ✅ (não existe) / ❌ (denunciar e bloquear) | Não há chat. Mas os **nomes visíveis já contam como conteúdo de usuário** e o jogo não tem denunciar nem bloquear (T-543). Lista do que falta na seção 5 |
| 6 | Política de privacidade | ⚠️ | A minuta em `docs/legal/pt/privacidade.md` está quase toda certa. Rascunho revisado na seção 6, com 9 diferenças para o advogado comparar |

---

## 1. Criptografia em trânsito

### 1.1 O que cada parte usa

| Parte | Protocolo | Criptografado? | Certificado | Onde conferi |
| --- | --- | --- | --- | --- |
| **Corrida online** (conectar, sala, comandos, snapshots, vozes, resultado) | **ENet sobre UDP puro**, porta 24600 | ❌ **Não** | Nenhum | `game/scripts/autoload/net.gd:65-77` (`create_server(port, 32)`) e `:92-99` (`create_client`); nenhuma chamada `dtls_*` em `game/scripts` (busca `dtls\|DTLS\|TLSOptions`: 0 resultados) |
| **Perfil no servidor de corrida** (o `c_hello` leva código, nome e o perfil inteiro em JSON; o servidor devolve o perfil) | O mesmo ENet/UDP | ❌ **Não** | Nenhum | `net.gd:127-135`, `net.gd:309-321`, `server_main.gd:56` |
| **Token do Supabase no modo conta** (desligado hoje) | O mesmo ENet/UDP (5º argumento do `c_hello`) | ❌ **Não** (viajaria às claras) | Nenhum | `net.gd:132-133`; já apontado em `docs/ONLINE_PLANO.md` seção 1 |
| **Login convidado e Google, renovação do token** (jogo → Supabase Auth) | **HTTPS** (`HTTPRequest` do Godot) | ✅ Sim | Certificado público do Supabase, validado pelo Godot (padrão `TLSOptions.client()`, que confere certificado e nome) | `game/scripts/account/client/supabase_auth.gd:35,69`; o jogo recusa URL sem `https://` (`account/account_config.gd:48`, `account/client/auth_client_config.gd:62`); só aceita `http://` para `127.0.0.1`/`localhost` de teste (`account_config.gd:61`); erro de certificado vira `"tls"` (`account/http_queue.gd:95`) |
| **Google no Android** (folha do Google, Credential Manager) | Dentro do Google Play services; o jogo recebe o ID token e manda ao Supabase por HTTPS | ✅ Sim (lado do Google: não conferido por mim; é o serviço do Google) | — | `account/client/google_native.gd:56-67`, `supabase_auth.gd:55-61` |
| **Google no PC** (navegador) | Navegador ↔ Google/Supabase por HTTPS; volta para o jogo em `http://127.0.0.1:<porta>` | ✅ Sim. A volta em `http` **não sai do computador** (só escuta em 127.0.0.1) e usa PKCE | — | `account/client/oauth_loopback.gd:30` (`listen(p, "127.0.0.1")`), `account/client/pkce.gd` |
| **Servidor de corrida → Supabase** (modo conta: conferir token, ler e gravar save) | HTTPS com a chave secreta (só no servidor) | ✅ Sim | Certificado público do Supabase | `account/supabase_api.gd:23-44` |
| **Links legais** (termos, privacidade) | HTTPS (abre o navegador) | ✅ Sim | Certificado da Vercel | `game/data/legal/legal_links.json:3`, `account/legal/legal_links.gd:8` |
| **Compras** | Não existem (só a "interface" vazia) | — | — | `game/scripts/shop/purchase_provider.gd:46-50` (sempre o provedor sem cobrança) |
| **Anúncios** | Não existem (gancho que sempre responde "indisponível") | — | — | `game/scripts/economy/ad_provider.gd:15-21` |
| **Chat** | Não existe | — | — | busca por `\bchat\b` em `game/scripts`: só falas do mecânico (`people/mechanic_lines.gd:19`) |

**Na demo enviada à Play o Multiplayer está no menu** (`game/scripts/ui/menu/menu_home.gd:14-21`, sem filtro de edição)
e o jogador digita o IP do servidor (padrão `127.0.0.1:24600`, `autoload/settings.gd:24`; campo em
`ui/lobby_screen.gd:131-150`). Não existe servidor público. Mesmo assim, o app **consegue** mandar dados pela rede sem
criptografia, e é isso que a Play pergunta. Conferido no código, não na tela do AAB.

### 1.2 Por que isso pesa (achados de segurança, em ordem de gravidade)

1. **O código de jogador vaza para a sala inteira.** `Room.lobby_state()` põe `"player_code"` de cada membro na
   lista enviada a todos (`game/scripts/net/room.gd:137-138`; enviado em `server_main.gd:245-249`). Sem o modo conta,
   **o código é a senha do perfil** (`server/README.md`, seção Segurança; `net/profile_store.gd:36-49`). Qualquer pessoa
   da sala pode digitar esse código em Opções e assumir o perfil do outro (`ui/options_pages.gd:156-164`). No modo conta,
   o mesmo campo leva o **id do usuário no Supabase** (`account/server_accounts.gd:47-48`), um identificador pessoal.
   O próprio jogo não usa esse campo para nada na tela (busca por `player_code` em `game/scripts/ui`: só mostra o código
   do próprio jogador). **Correção: tirar o campo do `lobby_state` (uma linha)**. Não corrigi: a tarefa é só relatório.
2. **Sem criptografia, quem está na mesma rede (Wi-Fi pública, operadora) lê o `c_hello`**: código de jogador (= senha),
   nome e o perfil inteiro (`net.gd:133-135`).
3. **O registro do servidor grava o código de jogador** junto com o nome (`server_main.gd:55`), e esse registro vai para o
   `journalctl` (`server/README.md`, seção 4). Ou seja, a "senha" fica escrita no log.
4. O servidor aceita qualquer nome no modo sem conta (só corta em 16 letras: `server_main.gd:54`, `room.gd:71`); o filtro de
   nomes (`account/name_rules.gd`) só roda no cadastro e no modo conta, não no nome digitado no lobby (`lobby_screen.gd:138`).

### 1.3 Caminho mais simples para ligar a criptografia: DTLS no próprio ENet

É a fase 3 do `docs/ONLINE_PLANO.md` (aprovada, não feita). Godot 4 já traz DTLS no ENet: não precisa de biblioteca nova.

| Opção | Bom | Ruim | Recomendação |
| --- | --- | --- | --- |
| **A. DTLS no ENet com certificado próprio embutido no jogo** | Mesmo transporte UDP (sem atraso a mais perceptível); sem domínio; certificado não vence tão cedo | Se a chave do servidor vazar, precisa de versão nova do jogo | **Esta** |
| B. DTLS com certificado de domínio (Let's Encrypt) | Troca de certificado sem atualizar o jogo | Precisa de domínio apontado para o VPS e renovação a cada 90 dias no servidor | Depois, se houver domínio |
| C. WebSocket com TLS | Usa HTTPS "comum" | TCP: atraso e travadas em corrida; reescrever a camada de rede | Não |

**Passos da opção A** (para a tarefa da fase 3; nada disto foi feito):

1. **Gerar a chave e o certificado** uma vez, no PC do Marco, com o próprio Godot (`Crypto.generate_rsa(2048)` e
   `Crypto.generate_self_signed_certificate(chave, "CN=chrome-dynasty-server,O=GameDev.M,C=BR", inicio, fim)`, validade de
   5 anos) ou com `openssl`. A **chave privada nunca entra no Git nem no jogo**: vai só para o VPS (`/opt/kaido/dtls/server.key`,
   permissão 600). O **certificado** (público) entra no jogo, por exemplo `res://data/net/server_cert.crt`.
2. **Servidor**: logo depois do `create_server`, chamar `peer.host.dtls_server_setup(TLSOptions.server(chave, certificado))`
   (a documentação do `ENetConnection` manda chamar "logo depois de criar o host"). Argumentos novos `--dtls-key=` e
   `--dtls-cert=`; em modo público, sem eles o servidor não liga.
3. **Cliente**: confiar **só** nesse certificado: `TLSOptions.client(certificado, "chrome-dynasty-server")` (o segundo valor
   é o `common_name_override`, então funciona com o IP do VPS, sem domínio). A documentação do `ENetConnection` pede
   `dtls_client_setup` **antes** de conectar, mas o `ENetMultiplayerPeer.create_client` já inicia a conexão por dentro.
   **A ordem exata no cliente precisa ser testada** na fase 3 (chamar em `peer.host` logo depois do `create_client`, antes
   do primeiro quadro, ou montar o `ENetConnection` à mão). Não testei.
4. **Subir o protocolo** (39) para que cliente sem DTLS seja recusado com mensagem clara.
5. **Jogo na mesma Wi-Fi com o PC do Marco** (`docs/REDE_WIFI.md`): ou usar o mesmo par de chave/certificado de teste no
   PC, ou permitir "sem criptografia" **só em build de depuração** (nunca no release).
6. **Testar**: `tools/net_test.sh` com DTLS, medir a CPU de novo com o medidor da T-536 (DTLS custa um pouco por pacote),
   e conferir que um cliente sem DTLS não entra.
7. **Só então** ligar o modo conta num servidor público (o token deixa de viajar às claras).

Enquanto isso não existir, **duas saídas para a demo** (decisão do Marco, ver PRECISA MARCO 1):
esconder o Multiplayer na edição demo (aí todo dado que sai do aparelho vai por HTTPS e a resposta da Play passa a
ser "Sim, criptografado"), ou manter e responder "Não".

---

## 2. Contas

### 2.1 Como o jogador é identificado hoje

| Forma | Existe? | Como funciona | Onde |
| --- | --- | --- | --- |
| **Código de jogador** (8 letras, gerado no aparelho) | ✅ Sim, é o que o servidor de corrida usa hoje | Gerado na 1ª abertura (`autoload/game_state.gd:97,114-121`). O servidor cria ou abre o perfil por esse código. **Funciona como senha**: quem sabe o código acessa o perfil (`server/README.md`, Segurança). Dá para digitar outro código em Opções (`ui/options_pages.gd:156-164`). Aparece na placa do menu (`ui/menu/menu_plates.gd:26`) e na tela de Perfil (`ui/profile/profile_screen.gd:141`) | `net/profile_store.gd`, `net/server_main.gd:45-56` |
| **Conta Supabase "convidado"** (usuário anônimo) | ✅ Sim, criada sozinha | Ao tocar "Jogar como convidado" (ou ao abrir, se já escolheu convidado), com internet e se as regras de idade permitirem, o jogo cria um usuário anônimo no Supabase (`autoload/account.gd:112-119`, `:239-249`, `:270-280`). O gatilho do banco cria uma linha em `player_profiles` com nome padrão, #número e código de amigo (`docs/conta/supabase_schema.sql:95-128`, `:379-428`) | `account/client/supabase_auth.gd:39-43` |
| **Conta Google** | ✅ Sim (opcional) | Android: folha nativa do Google (Credential Manager) → ID token → Supabase (`google_native.gd`, `supabase_auth.gd:55-61`). PC: navegador com PKCE. Convidado pode "ligar ao Google" mantendo o mesmo usuário | `account/client/google_login.gd` |
| **Google Play Games** | ❌ Não | Nenhum SDK do Play Games no AAB (seção 4.1) | — |
| **Senha nossa** | ❌ Não | Não existe usuário e senha. "Sem senha nem sessão nossa" (`supabase_schema.sql:11`) | — |
| **Autenticação no servidor de corrida** | ⚠️ Só no modo conta (desligado) | Com `--account=on`, o servidor confere o token do Supabase (ES256 pelo JWKS) e ignora código e perfil do cliente (`account/server_accounts.gd:1-9,85-125`). Desligado, só o código de jogador | `docs/MULTIPLAYER.md` linha 110 |

**Sessão no aparelho**: guardada **criptografada** em `user://account/session.dat`; a senha do arquivo mistura o id do
aparelho (`OS.get_unique_id()`) com um sal aleatório; o id do aparelho **não sai do aparelho** (só entra num hash local)
(`account/client/session_store.gd:3-6,69-70`; busca por `get_unique_id` em `game/scripts`: só esse uso fora de depuração).

### 2.2 Onde fica o perfil

**Não existe SQLite.** A pergunta do Marco cita SQLite, mas o projeto decidiu por JSON (o Godot não traz SQLite):

| Onde | Formato | O quê | Conferido |
| --- | --- | --- | --- |
| Servidor de corrida (modo sem conta, o de hoje) | **Um arquivo JSON por código** em `user://profiles/<CODIGO>.json` (no VPS: `~kaido/.local/share/godot/app_userdata/Kaido Bakuso/profiles/`) | O perfil de jogo inteiro | `net/profile_store.gd:1-6,27-28`; `server/README.md` tabela |
| Supabase (PostgreSQL) | Tabelas `auth.users` (do Supabase), `player_profiles`, `player_saves` (save em JSON, só no modo conta), `entitlements`, `gem_ledger`, `purchases`, `account_deletion_requests`, `audit_log` | Conta, cadastro e (quando ligar) save, direitos, gemas e compras | `docs/conta/supabase_schema.sql:95-312` (o cabeçalho ainda diz "PROPOSTA", mas o LOG da T-551/T-554 mostra login real em uso; **não conferi no banco** quais tabelas existem) |
| Aparelho | Arquivos em `user://` | Perfil, opções, sessão criptografada, estado da conta, idade e autorização do responsável | `MAPA_DE_DADOS.md` linhas 9-10 |

### 2.3 Campos guardados por jogador

| Campo pedido pelo Marco | Servidor de corrida (JSON) | Supabase | Aparelho | Observação |
| --- | --- | --- | --- | --- |
| **Nome** | Em memória e no **log** (`server_main.gd:54-55`); pode ir dentro do perfil na troca de nome (`profile/name_change.gd:123-135`) | `player_profiles.display_name` (`schema:97`). Com Google: nome do perfil Google em `auth.users` (metadados do Supabase; não conferido no banco) | `Settings.player_name` | — |
| **Foto** | ❌ Só o **id** de um avatar da galeria do jogo e um "usa foto própria: sim/não" (`profile/profile_info.gd:4-17`, `server_main.gd:158-159`) | Com Google: endereço da foto do Google em `auth.users` (padrão do Supabase; não conferido no banco). O jogo não lê esse campo | A foto escolhida fica em `user://profile/avatar_photo.png` e **não sai do aparelho** (`profile/avatar_photo.gd:11`, comentário em `protocol.gd` v37) | — |
| **Código** | ✅ `player_code` (nome do arquivo e dentro do perfil) | `friend_code` (8 letras), `legacy_player_code` (`schema:99-100`) | ✅ | No modo conta o código de amigo substitui o do aparelho (`account/account_profile_store.gd:31`) |
| **Garagem** | ✅ Peças, montagem, motor, turbo, escape, pinturas, adesivos, modelos salvos, cabine, caminhões, dano, rotas, Campanha, fretes, combustível e contadores, Carreira (`game_state.gd:77-104`) | `player_saves.profile` (só no modo conta, `schema:142-156`); `player_profiles.starting_cab/starting_body/protagonist` | ✅ | — |
| **Compras** | Recibos dentro da carteira (`economy/wallet.gd:54-55`, campo `receipts`) | `purchases` (`schema:190-218`), vazia: loja desligada (`schema:1367-1369`) | — | Demo sem compras |
| **Gemas** | Carteira (`wallet.gd:54`: `free`, `paid`, `ledger`) | `gem_ledger` (`schema:256-270`) | ✅ | Na demo, zero |
| **VIP** | `perks` (`shop/vip_perks.gd:15`) e direitos (`wallet` → `ent`) | `entitlements` (`schema:227-245`) | ✅ | Na demo, nada à venda |
| **Mensagens** | ❌ Não existe chat | ❌ | ❌ | Botões de voz mandam só o "pedido" (`c_voice`), nunca texto nem áudio (`net.gd:197-200`) |
| **IP** | O ENet conhece o IP enquanto a conexão existe; **nosso código não lê nem grava o IP** (busca por `get_remote_address\|get_peer(`: 0 resultados). O provedor do VPS pode registrar (não conferido: não há VPS) | O Supabase recebe o IP em cada chamada HTTPS (por exemplo, o limite de 30 convidados por hora **por IP**, `docs/conta/README.md:51-52`). Se fica gravado em tabela ou log do Supabase e por quanto tempo: **não conferido** | — | Também recebe o "User-Agent" padrão do Godot (nome do motor e do sistema) — comportamento do Godot, não conferido em captura |
| **ID do aparelho** | ❌ | ❌ | Só usado localmente para proteger a sessão (`session_store.gd:70`) | Nenhum id de publicidade |
| **Idade** | ❌ | ❌ (modo conta desligado) | `user://account/legal.json`: faixa, mês/ano (menor de 13: só a faixa), aceite, autorização com PIN em hash, tempo de jogo de 8 dias (`MAPA_DE_DADOS.md` linha 10) | — |
| **E-mail** | ❌ | Só com Google, em `auth.users` (padrão do Supabase). `player_profiles` **não** guarda e-mail (`schema:18`) | — | Divergência: `docs/CONTA_LOJA.md:570` diz "não guardamos e-mail"; o Supabase guarda o do Google |

---

## 3. Exclusão de conta

### 3.1 Como está

| O quê | Estado | Onde |
| --- | --- | --- |
| Página web de exclusão (pedido por e-mail, prazo de 7 dias) | ✅ Existe e foi publicada (LOG T-548; eu **não abri** o site) | `docs/legal/pt/excluir-conta.md` |
| Botão "Excluir conta" dentro do jogo | ❌ **Não existe**. Opções > Conta só tem "Ligar ao Google", "Sair da conta Google", nome e personagem | `ui/account/account_options.gd:9-48`; tarefa T-542 na fila (`QUADRO.md` linha 34) |
| "Sair da conta Google" | Só esquece a sessão **neste aparelho**; não apaga nada no Supabase | `autoload/account.gd:185-193` |
| "Apagar perfil (recomeçar)" | ✅ Existe, mas só zera o **perfil de jogo** local (`gs.new_profile()`); não apaga a sessão, a conta, a idade nem o perfil no servidor | `ui/options_pages.gd:165-178` |
| Função do banco para pedir exclusão | ✅ Pronta: `request_account_deletion('app'\|'web')` marca `deletion_pending`; `cancel_account_deletion()` desiste | `schema:1091-1145`, permissões `:1326-1331` |
| **Quem apaga depois do prazo** | ❌ **Ninguém.** O banco espera que "o servidor apague o usuário pela API de admin e chame `srv_mark_deletion_done`" (`schema:292,1067-1083`; `docs/conta/README.md:291-293`), mas **não existe código que faça isso** (busca por `mark_deletion_done\|admin/users` em `game/` e `tools/`: só o simulador de testes `tools/fake_supabase_t454.py`) | — |
| Perfis JSON do servidor de corrida | ❌ Sem ferramenta de exclusão; só apagando o arquivo à mão | `net/profile_store.gd` (não há função de apagar) |

**O que a Play exige** (lido em 2026-12-01, [regra de exclusão](https://support.google.com/googleplay/android-developer/answer/13327111)):
app que deixa criar conta precisa de **caminho dentro do app** e de **link na web**; a página pode ser um e-mail de
atendimento; ao excluir, apagar os dados ligados à conta (inclusive pedir ao provedor, aqui o Supabase); pode guardar
o necessário por segurança, fraude ou lei, **dizendo isso na política**. Contas criadas e usadas só offline não contam.
**A demo cria conta** (o convidado anônimo do Supabase, seção 2.1), então o botão no jogo é obrigatório.

### 3.2 Fluxo proposto (para a T-542)

1. **Onde**: Opções > Conta > **"Excluir conta"** (aparece para convidado com sessão e para conta Google). Tampa de
   segurança + diálogo de perigo, como o "Apagar perfil" (`options_pages.gd:166-184`).
2. **O diálogo explica**: o que será apagado, o que pode ficar por lei, o prazo de 7 dias e que dá para desistir.
   Na versão completa: "Excluir a conta não cancela a assinatura VIP" com atalho para Google Play > Assinaturas.
3. **Ao confirmar**: o jogo chama `request_account_deletion('app')` por HTTPS com o token do jogador (função pronta).
   Mostra "Pedido registrado. Sua conta será apagada em 7 dias. [Desistir]" (`cancel_account_deletion`).
   Sem internet: mostra o endereço da página web e o e-mail.
4. **No aparelho, junto**: apagar a sessão (`SessionStore.clear()`, `google.forget()`) e oferecer "apagar também o
   progresso deste aparelho". O registro de idade (`legal.json`) **deve ficar** (senão um menor bloqueado volta a passar
   pela tela de idade só excluindo a conta) — confirmar com o advogado.
5. **Quem apaga depois de 7 dias** (falta construir; ver PRECISA MARCO 3): uma função PL/pgSQL agendada com `pg_cron` no
   próprio Supabase, uma vez por dia: pega os pedidos pendentes com mais de 7 dias, marca como feitos e apaga o usuário de
   `auth.users` (o apagamento leva junto, em cascata, `player_profiles`, `player_saves`, `entitlements`, `gem_ledger`:
   `schema:96,143,229,258`). Disponibilidade do `pg_cron` no plano grátis: **não conferido**. Alternativa sem código:
   o Marco faz uma vez por semana no painel, com um roteiro SQL.
6. **Servidor de corrida**: no modo conta não há arquivo próprio (o save está no banco). No modo sem conta, apagar o
   `profiles/<CODIGO>.json` à mão quando o pedido vier por e-mail com o código.
7. **Pedido por e-mail** (página web): o Marco confere a identidade (e-mail da conta Google, ou o código de amigo para
   convidado) e chama a mesma rotina. **Convidado sem Google não tem e-mail**: na prática só o botão no jogo identifica a
   conta com segurança. Sugestão: mostrar o código de amigo em Opções > Conta para o convidado poder citá-lo.

| O que é apagado | O que fica (e por quê) | Prazo |
| --- | --- | --- |
| Usuário do Supabase Auth (id, e-mail, nome e foto do Google, id do Google), `player_profiles`, `player_saves`, `entitlements`, `gem_ledger`, sessões; perfil JSON do servidor de corrida | `purchases` **sem dono** (`user_id` vazio, `schema:192`) por obrigação fiscal (em regra 5 anos); `account_deletion_requests` sem dono (prova do pedido, `schema:279`); `audit_log` sem dono e sem dado pessoal (`schema:298-302`); registros de acesso pelo prazo legal [ADVOGADO: a guarda de 6 meses do Marco Civil, art. 15, é para pessoa jurídica; hoje o desenvolvedor é pessoa física] | Pedido + 7 dias de carência (`schema:1100`, `game_config account.deletion`); a política promete "até 7 dias" |

---

## 4. SDKs, plugins e o formulário "Segurança dos dados"

### 4.1 O que está dentro do AAB (conferido)

Comandos: `unzip -l builds/play/chrome-dynasty-demo-v1-5845de38.aab` (marcadores `*.version` e `*.properties` das
bibliotecas) e `unzip -p ... <arquivo>.properties`; busca por `firebase|crashlytics|admob|ads|analytics|billing|
appsflyer|facebook|measurement`: **0 resultados**. Dependências declaradas: `game/addons/gdm_google_sign_in/export_plugin.gd:7-11`.

| SDK / plugin | Versão no AAB | Para quê | Coleta dados? |
| --- | --- | --- | --- |
| **Motor Godot** (`libgodot_android.so`, `org.godotengine`) | 4.7.2 | O jogo | Nada por conta própria. Os envios são os do nosso código (tabela 1.1). O `HTTPRequest` manda o User-Agent padrão do Godot (não conferido em captura) |
| **Plugin GdmGoogleSignIn** (nosso, `gdm-google-sign-in.aar`) | 1 | Ponte para a folha do Google | Devolve o ID token ao jogo; o token é mandado ao Supabase (HTTPS) |
| **androidx.credentials** + **credentials-play-services-auth** | 1.5.0 | Credential Manager (login Google) | Ver linha do Google abaixo |
| **com.google.android.libraries.identity.googleid** | 1.1.1 | "Sign in with Google" | Ver abaixo |
| **Google Play services**: auth 21.1.1, auth-base 18.0.10, auth-api-phone 18.0.2, auth-blockstore 16.4.0, fido 21.0.0, identity-credentials 16.0.0-alpha02, base 18.5.0, basement 18.4.0, tasks 18.2.0 | (ao lado) | Dependências do login | **base, basement e tasks: o Google declara que não coletam dado do usuário** ([página do Google](https://developers.google.com/android/guides/play-data-disclosure)). Para auth/fido/identity o Google **não publica** ficha própria (procurei; não achei). Pelo que o Google diz do "Sign in with Google", o app recebe **nome, e-mail e foto do perfil** ([ajuda do Google](https://support.google.com/accounts/answer/12921417)), e esses dados não são usados para anúncios |
| **androidx** (activity, appcompat, biometric 1.1.0, core, fragment, lifecycle, splashscreen etc.) e **kotlinx-coroutines** | várias | Base do Android e do Credential Manager | Não coletam (bibliotecas de interface/sistema). A `androidx.biometric` é a origem das permissões `USE_BIOMETRIC`/`USE_FINGERPRINT` (manifesto do AAB, relatório `.txt`) |
| Anúncios (AdMob etc.) | ❌ ausente | — | — |
| Análise / falhas (Firebase, Crashlytics) | ❌ ausente | — | — |
| Cobrança (Play Billing) | ❌ ausente | — | — |
| Play Games Services | ❌ ausente | — | — |

Permissões do AAB: `INTERNET`, `VIBRATE`, `USE_BIOMETRIC`, `USE_FINGERPRINT` e a interna
`DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (relatório `.txt`, seção "manifesto"). O AAB leva o `client_config.json`
(endereço do Supabase, chave **publicável** e id do cliente Google, todos públicos por natureza) e **0** ocorrências de
`sb_secret_` (relatório `.txt`).

### 4.2 Regras da Play que mudam a resposta

Lidas em 2026-12-01 ([Segurança dos dados](https://support.google.com/googleplay/android-developer/answer/10787469)):
- **Coletar** = o dado sai do aparelho (também por SDK). Dado que só fica no aparelho não se declara.
- **Compartilhar** = mandar a terceiro. **Não conta** como compartilhar: prestador de serviço que trata em nosso nome
  (Supabase, provedor do VPS), obrigação legal, ação iniciada pelo usuário.
- **Criptografado em trânsito**: só pode responder "sim" se valer para **todo** dado que o app (com os SDKs) manda.
- **Opcional** só se todo usuário puder recusar sem perder o principal do app.
- **Endereço IP** não é um tipo próprio; só vira "Localização" se for usado para descobrir onde a pessoa está (não usamos).

### 4.3 Tabela para preencher o formulário (demo 0.1.0, como o código está hoje)

| Tipo de dado (Play) | Coletado? | Compartilhado? | Finalidade (Play) | Opcional ou obrigatório | Criptografado em trânsito | Origem no código |
| --- | --- | --- | --- | --- | --- | --- |
| **Informações pessoais > Nome** (nome do Google; nome de motorista no online) | Sim | Não | Funcionalidade do app; Gerenciamento de conta | **Opcional** (Google e online são opcionais) | Google: sim (HTTPS). Nome no online: **não** (ENet) | `supabase_auth.gd:55-61`, `net.gd:133-135` |
| **Informações pessoais > Endereço de e-mail** | Sim (só com Google) | Não | Gerenciamento de conta | Opcional | Sim (HTTPS) | Supabase Auth (Google) |
| **Informações pessoais > IDs de usuário** (id do Supabase, id do Google, código de jogador, código de amigo) | Sim | Não | Funcionalidade do app; Gerenciamento de conta | **Obrigatório (recomendado declarar assim)**: a conta convidado é criada sozinha ao jogar como convidado com internet (`account.gd:112-119`); só fica de fora quem joga sem internet | Supabase: sim. Código de jogador no online: **não** | `account.gd:270-280`, `net.gd:131-135` |
| **Atividade no app > Outras ações** (corridas online: comandos, resultados, perfil de jogo enviado ao servidor) | Sim (só no online) | Não | Funcionalidade do app | Opcional | **Não** (ENet) | `net.gd:133-135,188-194`, `server_main.gd:306-322` |
| **Atividade no app > Outro conteúdo gerado pelo usuário** (o nome visível aos outros) | Coberto por "Nome" acima | — | — | — | — | Se o advogado preferir, marcar também aqui |
| Fotos e vídeos | **Não** (a foto do perfil fica no aparelho; só vai o id da galeria) | — | — | — | — | `server_main.gd:158-159`, `profile_info.gd:4-8` |
| Outras informações pessoais (data de nascimento) | **Não** (fica em `legal.json`, no aparelho) | — | — | — | — | `MAPA_DE_DADOS.md:10` |
| Localização, contatos, mensagens, áudio, arquivos, agenda, saúde, histórico de navegação | Não | — | — | — | — | Nenhuma permissão nem código |
| Informações financeiras (compras) | **Não na demo** | — | — | — | — | `purchase_provider.gd:46-50` |
| Informações e desempenho do app (falhas, diagnóstico) | Não | — | — | — | — | Nenhum SDK; o medidor de desempenho só existe em depuração (`DECISOES.md`, T-561) |
| IDs do dispositivo ou outros | **Não** pelo nosso código | — | — | — | — | `session_store.gd:70` (só local). Ficha do SDK de login do Google: não publicada (seção 4.1) |

Perguntas gerais do formulário:

| Pergunta | Resposta hoje | Se o Multiplayer sair da demo (PRECISA MARCO 1) |
| --- | --- | --- |
| O app coleta ou compartilha dados? | Coleta: sim. Compartilha: não | Igual |
| Todos os dados são criptografados em trânsito? | **Não** | **Sim** (só sobra HTTPS) |
| O usuário pode pedir a exclusão? | Sim (página web + e-mail). **O caminho no app falta** (T-542) | Igual |
| O app permite criar conta? Como? | Sim: conta convidado e login com Google ("OAuth"/outro) | Igual |
| URL de exclusão de conta | `https://chrome-dynasty.vercel.app/legal/excluir-conta.html` [conferir o endereço exato publicado: não abri o site] | Igual |

### 4.4 O que muda na versão completa (para não esquecer)

| Quando ligar | Tipos novos no formulário |
| --- | --- |
| **Anúncios com prêmio** (direção de 01/12, `DECISOES.md` final) | O SDK de anúncios coleta normalmente **IDs do dispositivo (ID de publicidade)**, interações, diagnóstico e localização aproximada pelo IP, e **compartilha** com a rede de anúncios (finalidade "Publicidade"). Permissão `AD_ID`; aviso de consentimento; com público de 13 a 17, regras de anúncio para menores. Conferir a ficha do SDK escolhido no dia |
| **Compras / VIP** (Play Billing) | **Informações financeiras > Histórico de compras** (coletado, obrigatório para quem compra, finalidade funcionalidade e prevenção de fraude) |
| **Chat de guilda/geral** | **Mensagens > Outras mensagens no app**, e denúncias |
| **Modo conta ligado** | O save inteiro vai para o Supabase (`player_saves`) |

---

## 5. Chat

**Hoje não existe chat** (busca por `\bchat\b` em `game/scripts`: só falas do mecânico). A comunicação entre jogadores
é só por **botões de voz com falas gravadas** (`c_voice`, `net.gd:197-200`; decididas no servidor, `room.gd` /
`VoiceDirector`). Há um botão "insult" com falas gravadas (`docs/MULTIPLAYER.md` linha 156) e a opção "Falas fortes".

Mesmo sem chat, **o nome do jogador já é conteúdo de usuário** para a Play ([política de UGC](https://support.google.com/googleplay/android-developer/answer/9876937),
resumida em `docs/POLITICAS_PLAY_2026-10.md:45` e `ONLINE_PLANO.md` seção 5.6). Então denunciar e bloquear precisam
vir **antes** de abrir o online ao público (T-543).

| Requisito | Existe hoje? | O que falta | Onde já está planejado |
| --- | --- | --- | --- |
| Salas só por código | ✅ Sim: entrar exige o código de 6 letras; não há lista pública de salas (`server_main.gd:109-115`; nenhuma função de listar salas) | Nada (só manter) | `ONLINE_PLANO.md` 3.4 |
| Aceitar os termos antes de criar conteúdo | ⚠️ A tela de termos existe (T-541, `ui/legal/legal_screens.gd:135-156`); o servidor não confere se o jogador aceitou | No modo conta, o servidor conferir a versão aceita | T-541 |
| **Denunciar** jogador (nome) | ❌ | Tabela `reports` + função SQL + botão no lobby e no fim da corrida; guardar as últimas frases da sala | `ONLINE_PLANO.md` 5.4, fase 4 |
| **Bloquear** jogador | ❌ | Tabela `blocks` + "não entrar na mesma sala / esconder o nome" | idem |
| Silenciar (só no meu aparelho) | ❌ | Lista local | idem |
| Filtro de nomes | ⚠️ Existe (`account/name_rules.gd`, lista `data/account/name_filter.json`, pt/en/ja **em letras latinas**), mas **não roda no nome digitado no lobby** nem no servidor sem modo conta (`lobby_screen.gd:138`, `server_main.gd:54`) | Aplicar o `NameRules` no lobby e no servidor (os dois modos) | `ONLINE_PLANO.md` 5.3 item 5 |
| Filtro de palavras do chat (pt, en, ja) | ❌ | Função SQL com normalização NFKC, katakana→hiragana, números que imitam letras, letras repetidas; lista por língua (`chat_blocklist`) com licença conferida; bloquear links, e-mails, telefones e nomes de outros apps | `ONLINE_PLANO.md` 5.3 |
| Limite de mensagens | ❌ (nem para ações de hoje: `ONLINE_PLANO.md` seção 1, falha 5) | Limite por tipo no servidor e na função SQL | `ONLINE_PLANO.md` 5.2 e fase 1 |
| Menores sem texto livre | ⚠️ A regra existe nos documentos; no código só há "online fechado para menor sem autorização" (`lobby_screen.gd:63`) | Chat só de frases prontas para 13 a 17 | `ONLINE_PLANO.md` 5.6 |
| Moderação (painel, banimento) | ⚠️ `player_profiles.status` já aceita `banned` (`schema:121`) | Ações no painel e checagem no servidor | `ONLINE_PLANO.md` 5.4 |
| Guarda de mensagens e denúncias | ❌ | 30 dias (mensagens), 6 meses (denúncias); citar na política | `ONLINE_PLANO.md` 5.5 |
| Criptografia | ❌ | Chat local pelo ENet exige DTLS (seção 1.3); chat de guilda pelo Supabase já é HTTPS | — |

---

## 6. Política de privacidade: divergências e rascunho

### 6.1 Divergências entre minutas, documentos e código

| # | Documento diz | O código faz | Gravidade | Sugestão |
| --- | --- | --- | --- | --- |
| D1 | `privacidade.md` §5: "Os outros jogadores da sala veem seu nome, #número e caminhão" | Também recebem o **código de jogador** de todos (`room.gd:138`), que é a senha do perfil; no modo conta, o id do usuário | **Alta** (segurança) | Corrigir o código (tirar o campo); não mudar a política |
| D2 | `privacidade.md` §7 e `excluir-conta.md`: "apagada em até 7 dias" | Ninguém apaga depois do prazo; não há botão no jogo | **Alta** | T-542 + rotina de exclusão (seção 3.2) antes de publicar |
| D3 | `docs/conta/README.md:107`: o token vai "pela conexão (ENet com DTLS, etapa E2)" | Não há DTLS | Média | Corrigir o README quando a fase 3 sair, ou já marcar "planejado" |
| D4 | `docs/CONTA_LOJA.md:570`: "não guardamos e-mail" | O Supabase Auth guarda o e-mail de quem entra com Google (a minuta de privacidade já diz isso certo) | Baixa | Ajustar o CONTA_LOJA |
| D5 | `docs/RELEASE_ANDROID.md:60` manda usar `docs/POLITICA_PRIVACIDADE.md` | Esse arquivo está marcado "SUBSTITUÍDA" (`POLITICA_PRIVACIDADE.md:3`) e diz coisas falsas hoje ("não pede cadastro", "não possui compras") | Média | Apontar para `docs/legal/pt/privacidade.md` |
| D6 | `privacidade.md` §3: "Identificador de conta: com internet e conta online" | Correto, mas não diz que a conta convidado é **criada sozinha** ao jogar como convidado com internet | Baixa | Frase nova (rascunho 6.2, seção 3) |
| D7 | `privacidade.md` §7: "Registros técnicos do servidor até 6 meses" | Não há servidor público nem regra de guarda; o log grava o código de jogador (`server_main.gd:55`); o `journald` guarda por tamanho, não por prazo (padrão do Ubuntu, não conferido num VPS) | Média | Definir guarda no VPS; tirar o código do log; [ADVOGADO] art. 15 vale para pessoa jurídica |
| D8 | `MAPA_DE_DADOS.md:32`: "IDs do aparelho: não coletados" | Verdade para o nosso código; o Supabase recebe IP e User-Agent (seção 2.3) | Baixa | Citar IP e dados técnicos do Supabase (a minuta já cita IP em §3) |
| D9 | `excluir-conta.md`: "Dados no seu aparelho: use Opções > Apagar perfil" | O botão existe, mas só zera o perfil de jogo; sessão e idade continuam (`options_pages.gd:176`) | Baixa | Dizer "apaga o progresso; para apagar tudo, desinstale" |
| D10 | `dados.json`: `documento`, `endereco`, `regiao_supabase`, `empresa_servidor` vazios | — | Média | PRECISA MARCO 6 |
| D11 | Preset "Windows" (jogo completo) com `company_name` pessoal (`game/export_presets.cfg:76`); a demo já usa GameDev.M (`:180`) | — | Baixa | Trocar para GameDev.M antes de publicar o completo |

### 6.2 Rascunho revisado (para o advogado comparar com `docs/legal/pt/privacidade.md`)

> Rascunho, não publicado. Os campos `[preencher]` e `{{...}}` são os mesmos de `docs/legal/dados.json`.
> Escrito para a **demo na Google Play** (sem anúncios, sem compras). As linhas marcadas "quando ativado" ficam
> para a versão completa. Diferenças em relação à minuta atual: marcadas com **[novo]**.

---

**Política de Privacidade — Chrome Dynasty: Truck Dekotora**
Pacote `com.gdm.chromedynasty` · versão {{versao}} · {{data}}

**1. Quem cuida dos seus dados**
Controlador: {{responsavel}} (GameDev.M), [preencher: documento], [preencher: endereço]. Contato de privacidade:
gamedevm.ltda@gmail.com. Vale para o jogo no Android e no Windows e para o site do jogo.

**2. Em resumo**
- Não há anúncios, não vendemos dados e não criamos perfil para publicidade.
- Não pedimos localização, contatos, câmera, microfone nem acesso aos seus arquivos.
- Dá para jogar a Campanha sem internet e sem conta.
- **[novo]** Se você jogar como convidado com internet, criamos uma conta anônima (sem nome nem e-mail) para
  reconhecer você no online. Entrar com o Google é opcional.

**3. Que dados usamos, para quê e com qual base legal**

| Dado | Quando | Para quê | Base legal (LGPD) |
| --- | --- | --- | --- |
| Progresso, opções, foto escolhida, ajustes | sempre | o jogo funcionar | não saem do aparelho |
| Identificador da conta (convidado ou Google) e código de amigo | **[novo]** ao jogar como convidado com internet, ou ao entrar com o Google | criar e reconhecer a conta | execução de contrato (art. 7º, V) |
| E-mail, nome e foto do perfil Google, identificador Google | só se você entrar com o Google | login | execução de contrato |
| Nome no jogo, #número, personagem, cabine e caminhão, avatar da galeria do jogo | cadastro e online | mostrar você aos outros jogadores | execução de contrato |
| Código de jogador, nome, perfil do jogo (caminhão, peças, dinheiro do jogo, resultados) e comandos da corrida | multiplayer | fazer a corrida e guardar o perfil online | execução de contrato |
| Endereço IP, data, hora, tipo de aparelho/sistema informado pela conexão e registros técnicos | ao usar a internet no jogo e no site | conectar, segurança, combate a abuso | legítimo interesse (art. 7º, IX) |
| Faixa de idade (mês e ano; menor de 13: só a faixa), autorização do responsável e tempo de jogo (13 a 17) | primeira abertura | proteger crianças e adolescentes | obrigação legal (art. 7º, II) e melhor interesse (art. 14). **[novo]** Fica só no aparelho nesta versão |
| Mensagens que você nos manda | suporte, exclusão | responder e cumprir a lei | contrato, obrigação legal, exercício de direitos |
| E-mail no grupo de testadores | só se entrar no teste | liberar o teste | consentimento |
| Compras e saldo de gemas | **somente quando as compras forem ativadas** | entregar, restaurar, estornar, evitar fraude, obrigação fiscal | contrato, obrigação legal, legítimo interesse |
| Dados de anúncios | **somente quando os anúncios com prêmio forem ativados** (esta seção será reescrita antes) | — | — |

Não recebemos dados do seu cartão. A foto que você escolhe no aparelho **não sai do aparelho**; o identificador do
aparelho é usado só no próprio aparelho, para proteger a sua sessão **[novo]**.

**4. Permissões no Android**
Internet (login e online) e vibração. O componente de login do Google declara permissões de biometria; o jogo não
acessa a sua biometria.

**5. Com quem compartilhamos**
- **Supabase** (login e banco de dados), região [preencher: região do Supabase], em nosso nome;
- **Google** (login com Google, Google Play, grupo de testadores);
- **Empresa do servidor do online**: [preencher] (quando houver servidor público);
- **Vercel** (site) e **GitHub** (download para PC), que registram dados técnicos como o IP;
- autoridades, quando a lei ou ordem válida exigir.

Os outros jogadores da sala veem seu nome, #número, avatar da galeria e caminhão. Alguns fornecedores guardam dados
fora do Brasil; a transferência segue a LGPD (art. 33).

**6. O site**
Sem cookies de publicidade nem ferramentas de análise; guarda só o idioma escolhido no navegador.

**7. Por quanto tempo**

| Dado | Prazo |
| --- | --- |
| Conta e perfil online | até você pedir a exclusão; apagados em até 7 dias depois do pedido |
| Registros técnicos | [ADVOGADO: 6 meses se a guarda do Marco Civil se aplicar; senão, o mínimo para segurança] |
| Registros de compra (quando houver) | prazo da lei fiscal (em regra 5 anos), sem ligação com a conta apagada |
| Mensagens de suporte | até 2 anos |
| Dados no aparelho | até você apagar ou desinstalar |

**8. Como excluir a sua conta** **[novo: seção própria, exigida pela Play]**
- **No jogo**: Opções > Conta > **Excluir conta** [só depois da T-542]. Você tem 7 dias para desistir no mesmo lugar.
- **Sem abrir o jogo**: página [Excluir conta e dados](excluir-conta.html) ou e-mail para gamedevm.ltda@gmail.com com o
  assunto "Excluir conta - Chrome Dynasty".
- **O que apagamos**: conta e login, nome, #número, código de amigo, perfil e progresso nos nossos servidores, itens
  ligados à conta.
- **O que pode ficar**: registros de compra exigidos por lei (sem ligação com você), o registro de que você pediu a
  exclusão e registros técnicos pelo prazo legal.
- **No aparelho**: Opções > Apagar perfil apaga o progresso; para apagar tudo, desinstale o jogo.

**9. Seus direitos**
Confirmação, acesso, correção, anonimização, bloqueio, eliminação, portabilidade, informação sobre compartilhamento e
revogação do consentimento (LGPD, art. 18), pelo gamedevm.ltda@gmail.com. Reclamação à ANPD (gov.br/anpd). EEE e Reino
Unido: direitos do GDPR.

**10. Crianças e adolescentes**
O jogo é para **13 anos ou mais**. De 13 a 17 anos, o online e a conta na nuvem dependem da autorização do responsável.
Não usamos dados de crianças ou adolescentes para publicidade nem para perfis. Se soubermos de dados de menor de 13,
apagamos. Responsáveis podem pedir acesso ou exclusão pelo e-mail acima.

**11. Segurança**
Login e banco de dados usam conexão criptografada (HTTPS). **[mudar quando a fase 3 sair]** O tráfego da corrida online
ainda não é criptografado: não use informações pessoais no nome e não mostre seu código de jogador a ninguém. A sessão
da conta fica criptografada no aparelho **[novo]**. Em incidente com risco relevante, avisamos você e a ANPD.

**12. Mudanças**
Versão e data no topo; mudanças importantes avisadas no jogo ou no site.

---

## PRECISA MARCO

| # | Decisão | Opções | Recomendação |
| --- | --- | --- | --- |
| 1 | **Multiplayer na demo da Play** | (a) esconder o Multiplayer na edição demo até existir DTLS e servidor público; (b) manter e declarar "não criptografado" | **(a)**: não há servidor público, então o botão não serve para quem baixa; com (a) a Play mostra "dados criptografados em trânsito". É mudança de design (o menu muda), por isso pergunto |
| 2 | **Botão "Excluir conta" (T-542) antes do 1º envio para revisão** | (a) fazer agora, antes de enviar o AAB; (b) enviar ao teste fechado e fazer depois | **(a)**: a demo cria conta convidado, e a regra pede o caminho no app. Mandar sem ele arrisca rejeição |
| 3 | **Quem apaga a conta depois dos 7 dias** | (a) função PL/pgSQL agendada com `pg_cron` no Supabase (automático); (b) o Marco apaga uma vez por semana no painel com um roteiro SQL; (c) o servidor Godot faz (precisa de servidor ligado o tempo todo) | **(a)** (é SQL, linguagem que você já conhece); (b) serve enquanto houver poucos pedidos |
| 4 | **Corrigir o vazamento do código de jogador no lobby e no log** | (a) tarefa pequena agora; (b) junto com a fase 1 do online | **(a)**: é uma linha e é falha de segurança real (D1, 1.2) |
| 5 | **DTLS (fase 3 do ONLINE_PLANO)** | Certificado próprio embutido no jogo (A) · certificado de domínio (B) | **A**, antes de qualquer servidor público ou do modo conta |
| 6 | **Campos `[preencher]` da política** | documento, endereço, região do Supabase (painel do Supabase > Settings), empresa do servidor | Você já decidiu não publicar CPF e endereço; **o advogado diz** o que a política e a Play exigem para pessoa física. A região você copia do painel |
| 7 | **Guarda de registros (6 meses)** | Manter a promessa · reduzir ao mínimo | **Perguntar ao advogado**: o art. 15 do Marco Civil fala em pessoa jurídica |
| 8 | **"IDs de usuário" no formulário** | Declarar **obrigatório** (a conta convidado nasce sozinha) · mudar o jogo para só criar a conta quando o jogador pedir o online, e declarar opcional | **Obrigatório** agora (mais seguro e sem mexer no jogo) |
| 9 | **Rascunho 6.2 para o advogado** | Mandar junto com a lista de divergências 6.1 | Sim |

## Fontes conferidas na web (2026-12-01)

- [Google Play: Segurança dos dados](https://support.google.com/googleplay/android-developer/answer/10787469)
- [Google Play: exclusão de conta](https://support.google.com/googleplay/android-developer/answer/13327111)
- [Google Play services: dados coletados pelos SDKs](https://developers.google.com/android/guides/play-data-disclosure)
- [Google: o que o "Sign in with Google" compartilha](https://support.google.com/accounts/answer/12921417)
- [Godot: ENetConnection (dtls_server_setup, dtls_client_setup)](https://docs.godotengine.org/en/stable/classes/class_enetconnection.html)
- [Godot: TLSOptions](https://docs.godotengine.org/en/stable/classes/class_tlsoptions.html)
- [Godot: ENetMultiplayerPeer](https://docs.godotengine.org/en/stable/classes/class_enetmultiplayerpeer.html)

Não conferido: tabelas e logs reais do projeto Supabase (o que fica gravado de IP e User-Agent e por quanto tempo),
o site publicado, a tela do AAB num celular, o comportamento do DTLS no cliente com `ENetMultiplayerPeer`.
