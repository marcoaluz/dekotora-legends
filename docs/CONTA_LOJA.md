# Conta, login e loja: plano (T-439, 2026-11-16) — PROPOSTA, PENDENTE DO MARCO

Só planejamento: nada disto está no jogo. Regra que vale para tudo abaixo (`docs/ECONOMIA.md`, aprovada):
**dinheiro de verdade só compra aparência e atalho de espera, nunca poder de corrida.**
Regra de rede (P64, `docs/MULTIPLAYER.md`): **o servidor não confia no cliente.**

## Resumo em 12 linhas

1. **Ninguém é obrigado a fazer login.** Na primeira abertura o jogador escolhe "Entrar com Google" ou "Jogar como convidado". O convidado joga tudo (Campanha, fretes, online com amigos) e pode ligar a conta ao Google depois, sem perder nada.
2. **Login recomendado:** convidado automático + Google no Android. No PC, por enquanto, "vincular com o celular" (um código de 6 letras). Nada de senha própria.
3. **Primeira abertura:** nome → personagem → cabine → caminhão (baú pequeno) → cores → primeira corrida. Tudo pode ser trocado depois na garagem.
4. **Cabine paga: a americana.** Ela é só visual (não muda nada na corrida), é a mais diferente das outras e não é a cara do Dekotora clássico. O **baú pequeno não pode ser pago**: ele tem números de carga, e vender isso seria vender progresso.
5. **Antes de vender a americana:** confirmar a licença do modelo (Kenworth W990, pendente desde a T-115) e garantir que ela recebe tantas peças quanto as outras cabines.
6. **Grátis:** tudo que mexe em corrida ou progresso (peças, motores, carrocerias, rotas, Campanha). **Pago:** cabine americana e, depois, pinturas especiais, "peles" de mural, buzinas, vozes, adesivos, gemas para pular espera, passe de temporada e VIP.
7. **Compra:** o celular compra no Google Play e manda o "recibo" ao nosso servidor. O servidor confere com o Google e grava o **direito** na conta. Só então o jogo libera o item. Estorno tira o direito; "Restaurar compras" busca de novo.
8. **PC:** não vender no PC agora. O PC usa o que a conta já tem (comprado no celular).
9. **Bloqueio:** no cliente, cadeado na garagem. No servidor, a sala online só aceita a cabine paga se a conta tiver o direito. Perfis de teste ganham um papel "testador".
10. **Banco no servidor:** tabelas SQL (conta, identidade, sessão, perfil, produto, direito, compra), em SQLite dentro do próprio servidor Godot no começo. Escritas para migrar fácil para PostgreSQL.
11. **Antes de cobrar, o Google exige** conta de desenvolvedor, perfil de pagamentos, teste fechado, política de privacidade, exclusão de conta (no app e na web) e formulário de segurança de dados. Há também lei brasileira para conferir (LGPD, ECA Digital).
12. **Esforço estimado:** ~20 a 33 sessões de trabalho, mais 2 a 4 semanas de calendário com o Google. Ordem e dependências na seção (h).

---

## 0. Como está hoje (o ponto de partida)

| Item | Hoje | Onde |
| --- | --- | --- |
| Identidade | **Código de jogador** de 8 letras, criado no aparelho. Quem souber o código "vira" aquele jogador (não há senha nem sessão) | `game_state.gd` `_make_player_code`, `adopt_player_code` |
| Perfil no servidor | Um JSON por código em `user://profiles/` | `net/profile_store.gd` |
| Sincronizar | Se o perfil do aparelho tem `rev` maior, **o servidor adota o perfil inteiro do cliente** (dinheiro, peças, modelos comprados) | `profile_store.gd:54-61` |
| Cabine online | "Cabine é só visual: aceita a do cliente" | `server_main.gd:144` |
| Modelos pagos com ¥ | `owned_bodies`; o modo de teste (`Settings.dev_unlock`) libera tudo, **inclusive se ligado no servidor** | `game_state.gd:476-480` |
| Rede | ENet (UDP) **sem criptografia** | `net/` |
| Android | Export com Gradle desde a T-457 (`use_gradle_build=true`, plugin do Google nativo); pacote `com.gdm.chromedynasty` (antes `com.marco.kaidobakuso`) | `game/export_presets.cfg` |
| Ganchos | `AdProvider` e `GemProvider` existem e sempre respondem "indisponível" | `game/scripts/economy/` |
| Nome e personagem | Nome em `Settings.player_name` ("Jogador"); protagonista homem/mulher já existe (`protagonist`, T-369) | `settings.gd`, `game_state.gd:1581` |

Para vender, as três primeiras linhas precisam mudar. Hoje um perfil editado no aparelho "compra" qualquer coisa no servidor.

---

## (a) Primeira abertura: telas

### Caminho normal (celular)

```
[1 Logo]  →  [2 Boas-vindas]  →  [3 Nome]  →  [4 Personagem]  →  [5 Cabine]
                                                                       ↓
           [8 Primeira corrida]  ←  [7 Resumo]  ←  [6b Cores]  ←  [6 Caminhão]
```

**Tela 2 — Boas-vindas**
```
┌───────────────────────────────────────────────────┐
│          CHROME DYNASTY: TRUCK DEKOTORA           │
│                                                   │
│        [ G   ENTRAR COM GOOGLE        ]           │
│        [     JOGAR COMO CONVIDADO     ]           │
│                                                   │
│  Convidado: o progresso fica neste aparelho.      │
│  Dá para ligar ao Google depois (Opções > Conta). │
│                                                   │
│  Ao continuar você aceita os Termos e a           │
│  Política de Privacidade.        [Termos] [Priv.] │
└───────────────────────────────────────────────────┘
```
- Sem internet: o botão do Google fica cinza ("sem internet: entre como convidado e ligue ao Google depois").
- No PC, o botão do Google vira **[ VINCULAR COM O CELULAR ]** (seção b).

**Tela 3 — Nome do motorista**
```
┌───────────────────────────────────────────────────┐
│  COMO TE CHAMAM NA ESTRADA?                       │
│  [ Tigre de Osaka______ ]   [🎲 Sortear]           │
│  3 a 16 letras/números. Aparece para os amigos.   │
│                                 [VOLTAR] [SEGUIR] │
└───────────────────────────────────────────────────┘
```
- Regras: 3 a 16 caracteres (letras, números, espaço, `-` e `_`) e um filtro de palavrões (pt, en, ja), conferido **no servidor**.
- **Não precisa ser único:** nas listas aparece com um número curto, por exemplo `Tigre de Osaka #4821`.
- Trocar o nome depois: uma vez grátis, depois uma vez a cada 30 dias (pergunta 6).
- "Sortear" monta um apelido de estrada (palavra + lugar), e o jogador só confirma.

**Tela 4 — Personagem:** reaproveita o `protagonist_picker` que já existe (homem / mulher, retrato com fundo NIGHT). A voz do botão de voz sai do personagem.

**Tela 5 — Cabine**
```
┌───────────────────────────────────────────────────┐
│  ESCOLHA A CABINE          (troca grátis depois)  │
│   ◀  [ caminhão girando no palco da garagem ]  ▶  │
│   Cara chata · Japonesa alta · Curta · HAYATE     │
│   larga · HAYATE 4 faróis · 🔒 Americana (LOJA)   │
│                                 [VOLTAR] [SEGUIR] │
└───────────────────────────────────────────────────┘
```
- As 5 cabines grátis vêm primeiro; a "cara chata" já vem marcada.
- A americana aparece **por último**, com cadeado, e nunca vem marcada. Tocar nela mostra "Disponível na loja depois do tutorial" e **não abre a loja aqui** (vender no meio do cadastro passa má impressão). Pergunta 4: mostrar ou esconder nesta tela.

**Tela 6 — O caminhão (parte de trás)**
```
┌───────────────────────────────────────────────────┐
│  SEU PRIMEIRO CAMINHÃO: BAÚ PEQUENO (6 t)         │
│  [ baú pequeno com a cabine escolhida ]           │
│  Próximos: Baú médio · Baú longo · Graneleira     │
│  (silhuetas: "libera com ¥ e Fama na garagem")    │
└───────────────────────────────────────────────────┘
```
Por que o baú pequeno é fixo (recomendação):
- As carrocerias têm números que pesam no jogo: **capacidade de carga** (6 / 12 / 16 / 14 t), massa e agilidade (`BodyDef`).
- Se a escolha fosse livre, todo mundo pegaria o longo, e não sobraria a meta de "crescer de caminhão".
- Por isso, aqui o jogador escolhe a **aparência** (cabine e cores), não os números.

Alternativas na pergunta 3: escolher entre os 4 caminhões grátis de hoje, ou entre o baú pequeno e o Canter.

**Tela 6b — Cores:** 8 combinações prontas de cor da cabine e do baú, mais "personalizar depois na garagem". Pode ser pulada.

**Tela 7 — Resumo:** o caminhão no palco com nome, personagem e "Pronto para a estrada?". Depois, **Tela 8**: fase 1 da Campanha, com a abertura do duelo.

### Quem já tem perfil (os perfis de teste de hoje)
- Não passa pelo cadastro.
- Na primeira abertura da versão nova aparece **uma vez**: "Agora existem contas. [Ligar ao Google] [Depois]".
- O perfil local vira o perfil do convidado desse aparelho (seção e).

### Jogar sem login (convidado)
- **No aparelho:** o jogo cria um **segredo do aparelho** aleatório e guarda em `user://`. Não aparece para ninguém.
- **No servidor:** na primeira vez que conecta, o servidor cria uma **conta convidado** ligada a esse segredo. Ele guarda só o resumo (hash) do segredo, nunca o segredo.
- **Offline:** Campanha, fretes e corrida rápida funcionam sem internet, como hoje. Online com amigos também funciona como convidado.
- **Comprar sendo convidado:** pode (menos atrito). O jogo avisa: "Ligue ao Google para não perder suas compras se trocar de celular". Mesmo sem isso, "Restaurar compras" do Google Play recupera itens permanentes (seção d).
- **Risco do convidado:** desinstalou ou trocou de celular sem ligar ao Google, perde o progresso. O backup automático do Android às vezes devolve o `user://`, mas não dá para contar com isso.

### Migrar convidado → conta Google (Opções > Conta > "Ligar ao Google")

| Situação | O que acontece |
| --- | --- |
| Esse Google **nunca** foi usado no jogo | O Google vira mais uma "chave" da **mesma** conta. Nada é copiado e nada se perde. |
| Esse Google **já tem** progresso (outro celular) | Tela "Qual progresso manter?" com dois cartões (nome, Fama, ¥, caminhão, fase da Campanha). O escolhido continua; o outro fica **arquivado por 30 dias** (não é apagado na hora). **As compras das duas contas ficam juntas na que sobra**: compra nunca se perde. |
| Mesmo Google em dois celulares | Os dois entram na mesma conta. Valem as regras de hoje (`rev`), só que com o servidor mandando (seção e). |

**Nunca somar ¥ ou Fama de duas contas:** seria uma fábrica de dinheiro com contas convidado.

---

## (b) Opções de login (Godot 4.7, Android e PC)

| Opção | Como funciona | A favor | Contra |
| --- | --- | --- | --- |
| **1. Convidado** (segredo do aparelho) | O aparelho gera um segredo; o servidor guarda só o hash | Zero atrito, funciona offline, sem dados pessoais | Perde tudo se perder o aparelho sem ligar a outra conta |
| **2. Google no Android: "Sign in with Google" (Credential Manager)** | Janela do Google no celular, que devolve um **token de identidade** (um JWT assinado pelo Google). O servidor confere a assinatura e guarda o `sub` (número fixo da conta Google) | O mesmo `sub` também sai no PC (login pelo navegador), então é a mesma conta nos dois; não depende do Play Games | É a API nova do Google (a antiga, "Google Sign-In", foi descontinuada). **Não achei um plugin Godot oficial**: provavelmente escrevemos um plugin Android pequeno (Kotlin) ou testamos um da comunidade |
| **3. Google Play Games Services (PGS v2)** | Login automático do Play Games; o servidor troca um "código de servidor" pelo id do jogador | Plugin da organização oficial (`godot-sdk-integrations/godot-play-game-services`, Godot 4.3+); muitas vezes entra sem tocar em nada | Só existe no Android (o nosso .exe do PC não tem Play Games); exige perfil do Play Games; o id é "do Play Games", não "do Google", e o PC precisaria de outra ligação |
| **4. Conta própria (e-mail e senha)** | Cadastro nosso | Independe do Google | **Não recomendo:** guardar senha com segurança, recuperar senha por e-mail, suporte e mais dados pessoais (LGPD). Muito trabalho e risco para pouco ganho |
| **5. PC: "vincular com o celular"** | O PC mostra um código de 6 letras (vale 10 min). No celular já logado: Opções > Conta > "Entrar no PC" > digita o código | Muito simples, não precisa de Google no PC, reaproveita a ideia do código de jogador | O jogador precisa ter o jogo no celular (é o nosso foco) |
| **6. PC: Google pelo navegador** | O jogo abre o navegador, o jogador entra no Google e volta ao jogo (OAuth "app instalado" com retorno local e PKCE) | Mesmo `sub` do Android | Mais trabalho (servidor local temporário no PC, tela de consentimento do Google); deixar para depois |
| 7. Serviço pronto (Supabase, Nakama, Firebase) | Login, contas e validação de compra prontos, hospedados ou num Docker | Menos código nosso para login | Mais um sistema para manter, com outra linguagem e custo mensal; o Nakama tem cliente Godot e validação do Google pronta. Fica como plano B do lado do servidor (seção c) |

**Recomendação:**
- **Fase 1:** convidado (1) + Google no Android (2) + vincular com o celular no PC (5).
- **Plano B do Google no Android:** se o teste técnico (etapa E1) mostrar que o Credential Manager no Godot dá muito trabalho, usar o PGS (3).
- **Depois, se quiser:** Google pelo navegador no PC (6).

**Pré-requisito técnico de todo plugin Android:** ligar o **build com Gradle** no export Android. Hoje está desligado: muda o jeito de gerar o APK (primeira vez mais lenta, precisa do "Android build template"). Os dois plugins de compra e login dependem disso.

**Segurança da rede:**
- Login e compra mandam "fichas" (tokens) pela rede. Hoje o ENet vai **sem criptografia**: alguém no mesmo Wi-Fi poderia copiar uma ficha.
- O Godot 4 tem **DTLS** no ENet (a versão UDP do HTTPS). Para usar, precisamos de um domínio e um certificado gratuito (Let's Encrypt) no VPS.
- Isso entra na etapa E2.

**Depois do login, o servidor entrega uma sessão:**
- É uma ficha aleatória longa que vale 30 dias e se renova sozinha.
- O jogo guarda a sessão e reconecta sem pedir login de novo.
- O **código de jogador de hoje deixa de abrir o perfil**. Ele vira só "código de amigo", público.

---

## (c) Modelo de dados no servidor (estilo SQL)

**Onde guardar.** Três opções:

| Opção | Como | A favor | Contra |
| --- | --- | --- | --- |
| **A (recomendada para começar)** | O próprio servidor Godot com **SQLite** (addon `godot-sqlite`, um arquivo `.db` no VPS). O servidor fala direto com o Google por HTTPS | Mantém a regra "jogo e servidor no mesmo projeto"; um processo só; você pode abrir o `.db` no "DB Browser for SQLite" | O addon precisa ser testado no Godot 4.7 Linux (E1); sem servidor web, a exclusão de conta pela web fica num formulário/e-mail e os estornos por consulta periódica (não por aviso instantâneo) |
| B | Servidor Godot (corrida) + **serviço pequeno de conta em Python + PostgreSQL** | Bibliotecas oficiais do Google; HTTPS de verdade (avisos instantâneos do Google, página de exclusão); `psql` para você consultar | Duas linguagens e dois serviços para manter: **muda a stack (decisão sua)** |
| C | Supabase ou Nakama | Login e validação prontos | Dependência de terceiro, custo mensal, outra forma de trabalhar |

Recomendo A agora (amigos e teste fechado) com o SQL abaixo, que serve para SQLite e PostgreSQL quase sem mudança. Passar para B quando vier a **assinatura VIP**: assinatura precisa dos avisos instantâneos do Google (renovação, atraso de pagamento). Pergunta 9.

```sql
-- ===================== CONTAS =====================
-- Uma linha por jogador. O "id" é interno e nunca aparece na tela.
CREATE TABLE accounts (
  account_id      TEXT PRIMARY KEY,            -- UUID
  created_at      TIMESTAMP NOT NULL,
  status          TEXT NOT NULL DEFAULT 'active', -- active | deletion_pending | deleted | banned
  role            TEXT NOT NULL DEFAULT 'player', -- player | tester | admin (tester = libera todo item pago)
  display_name    TEXT NOT NULL,               -- "Tigre de Osaka"
  name_tag        INTEGER NOT NULL,            -- 4821 -> "Tigre de Osaka #4821"
  name_changed_at TIMESTAMP,
  friend_code     TEXT UNIQUE NOT NULL,        -- o antigo "código de jogador", agora só para amigos
  merged_into     TEXT REFERENCES accounts(account_id)  -- conta arquivada na migração (30 dias)
);

-- As "chaves" que abrem uma conta. Uma conta pode ter várias (convidado + Google).
CREATE TABLE identities (
  identity_id  INTEGER PRIMARY KEY,
  account_id   TEXT NOT NULL REFERENCES accounts(account_id),
  provider     TEXT NOT NULL,          -- guest | google | pgs
  subject      TEXT NOT NULL,          -- guest: hash do segredo do aparelho; google: "sub" do token
  created_at   TIMESTAMP NOT NULL,
  last_used_at TIMESTAMP,
  UNIQUE (provider, subject)           -- um mesmo Google não abre duas contas
);
-- Não guardamos e-mail nem foto do Google (menos dado pessoal = menos risco LGPD).

-- Sessões (o jogo reconecta sem pedir login). Guardamos só o hash da ficha.
CREATE TABLE sessions (
  token_hash   TEXT PRIMARY KEY,
  account_id   TEXT NOT NULL REFERENCES accounts(account_id),
  platform     TEXT NOT NULL,          -- android | windows
  created_at   TIMESTAMP NOT NULL,
  expires_at   TIMESTAMP NOT NULL,
  revoked      INTEGER NOT NULL DEFAULT 0
);

-- Código de 6 letras para entrar no PC pelo celular.
CREATE TABLE link_codes (
  code        TEXT PRIMARY KEY,
  account_id  TEXT,                    -- preenchido quando o celular confirma
  created_at  TIMESTAMP NOT NULL,
  expires_at  TIMESTAMP NOT NULL,      -- 10 minutos
  used_at     TIMESTAMP
);

-- ===================== PERFIL (o "save") =====================
-- O mesmo JSON do GameState de hoje, agora por conta. "rev" continua sendo o contador de versões.
CREATE TABLE profiles (
  account_id  TEXT PRIMARY KEY REFERENCES accounts(account_id),
  profile     TEXT NOT NULL,           -- JSON (no PostgreSQL: JSONB)
  rev         INTEGER NOT NULL,
  updated_at  TIMESTAMP NOT NULL
);

-- ===================== LOJA =====================
-- Produtos à venda. O id é o mesmo cadastrado no Google Play Console.
CREATE TABLE products (
  product_id  TEXT PRIMARY KEY,        -- 'cab_americana'
  kind        TEXT NOT NULL,           -- permanent | consumable | subscription
  active      INTEGER NOT NULL DEFAULT 1,
  title_key   TEXT NOT NULL            -- chave de tradução em data/i18n
);

-- O que cada produto entrega (um produto pode entregar vários itens).
CREATE TABLE product_grants (
  product_id      TEXT NOT NULL REFERENCES products(product_id),
  entitlement_key TEXT NOT NULL,       -- 'cab:americana' | 'gems' | 'pass:s1'
  quantity        INTEGER NOT NULL DEFAULT 1,   -- para gemas: quantas
  PRIMARY KEY (product_id, entitlement_key)
);

-- COMPRAS: uma linha por recibo do Google. Nunca se apaga (é o "extrato").
CREATE TABLE purchases (
  purchase_id     INTEGER PRIMARY KEY,
  account_id      TEXT NOT NULL REFERENCES accounts(account_id),
  store           TEXT NOT NULL DEFAULT 'google_play',
  product_id      TEXT NOT NULL REFERENCES products(product_id),
  purchase_token  TEXT NOT NULL UNIQUE, -- o "recibo": o mesmo recibo não vale duas vezes
  order_id        TEXT,                 -- "GPA.1234-..." (aparece no e-mail do Google do jogador)
  state           TEXT NOT NULL,        -- pending | verified | acknowledged | consumed | refunded | canceled
  is_test         INTEGER NOT NULL DEFAULT 0,   -- compra de testador de licença (não cobra)
  price_micros    INTEGER,              -- 9990000 = R$ 9,99
  currency        TEXT,                 -- 'BRL'
  purchased_at    TIMESTAMP,
  verified_at     TIMESTAMP,
  acknowledged_at TIMESTAMP,
  refunded_at     TIMESTAMP,
  google_raw      TEXT                  -- resposta do Google guardada para conferência
);

-- DIREITOS ("entitlements"): o que a conta pode usar. É ISTO que o jogo consulta.
CREATE TABLE entitlements (
  entitlement_id  INTEGER PRIMARY KEY,
  account_id      TEXT NOT NULL REFERENCES accounts(account_id),
  entitlement_key TEXT NOT NULL,       -- 'cab:americana'
  source          TEXT NOT NULL,       -- purchase | tester | legacy | gift | pass
  purchase_id     INTEGER REFERENCES purchases(purchase_id),
  status          TEXT NOT NULL DEFAULT 'active',  -- active | revoked
  granted_at      TIMESTAMP NOT NULL,
  revoked_at      TIMESTAMP,
  revoke_reason   TEXT                 -- 'refund' | 'chargeback' | 'admin'
);

-- Gemas (depois): extrato com entradas e saídas; o saldo é a soma.
CREATE TABLE gem_ledger (
  entry_id    INTEGER PRIMARY KEY,
  account_id  TEXT NOT NULL REFERENCES accounts(account_id),
  delta       INTEGER NOT NULL,        -- +100 compra, -10 encher tanque
  reason      TEXT NOT NULL,           -- purchase | refuel | rush_repair | recover_pay | refund
  ref         TEXT,                    -- purchase_id ou id da ação
  created_at  TIMESTAMP NOT NULL
);

-- Pedidos de exclusão de conta (exigência do Google Play e LGPD).
CREATE TABLE deletion_requests (
  account_id    TEXT PRIMARY KEY REFERENCES accounts(account_id),
  requested_at  TIMESTAMP NOT NULL,
  via           TEXT NOT NULL,         -- app | web
  done_at       TIMESTAMP
);

-- Diário de auditoria (quem fez o quê; ajuda a investigar fraude e suporte).
CREATE TABLE audit_log (
  log_id      INTEGER PRIMARY KEY,
  at          TIMESTAMP NOT NULL,
  account_id  TEXT,
  action      TEXT NOT NULL,           -- login | link | purchase_ok | purchase_refused | refund | grant | ...
  detail      TEXT
);
```

Consultas do dia a dia:

```sql
-- O jogador pode usar a americana?
SELECT 1 FROM entitlements
 WHERE account_id = :conta AND entitlement_key = 'cab:americana' AND status = 'active';

-- Estorno chegou do Google: marca a compra e tira o direito (numa transação só)
UPDATE purchases    SET state = 'refunded', refunded_at = :agora WHERE purchase_token = :token;
UPDATE entitlements SET status = 'revoked', revoked_at = :agora, revoke_reason = 'refund'
 WHERE purchase_id = (SELECT purchase_id FROM purchases WHERE purchase_token = :token);

-- Saldo de gemas
SELECT COALESCE(SUM(delta), 0) FROM gem_ledger WHERE account_id = :conta;

-- Vendas do mês (sem as compras de teste)
SELECT product_id, COUNT(*), SUM(price_micros) / 1e6 AS valor
  FROM purchases
 WHERE state IN ('verified', 'acknowledged', 'consumed') AND is_test = 0
   AND purchased_at >= :inicio_mes
 GROUP BY product_id;
```

Backup: copiar o `.db` uma vez por dia para fora do VPS (o `.db` passa a guardar dinheiro de verdade).

### Decisão: Supabase (T-441, aprovada pelo Marco em 2026-11-17)

O Marco criou um projeto Supabase (PostgreSQL 17) e **aprovou a opção B com Supabase** (2026-11-17) no lugar de "Python + PostgreSQL próprio". O servidor Godot continua fazendo a corrida e **valida o login** (confere o JWT do Supabase antes de agir).
- **Exclusão de conta: 7 dias** (aprovado em 2026-11-17, o recomendado).
- **Login:** no PC, entrar com Google pelo navegador (opção 6 da seção b), no lugar de "vincular com o celular" (opção 5), que sai do plano. No celular (Android), entrar com Google Play (Play Games) ou com a conta Google.

- **Identidade:** fica com o Supabase Auth (`auth.users`), com o Google e o **convidado = login anônimo**, que depois
  vira Google com `linkIdentity` (o id não muda). Saem do plano as tabelas `accounts`, `identities`, `sessions` e `link_codes`.
- **Tabelas em `public`:**
  - `player_profiles` (nome #número, código de amigo, papel, personagem, cabine e caminhão iniciais);
  - `player_saves` (JSON + `rev`);
  - `products` e `product_grants`;
  - `purchases` (recibo único);
  - `entitlements`;
  - `gem_ledger`;
  - `account_deletion_requests`;
  - `audit_log`;
  - `game_config` (chave/valor).
- **Segurança:** RLS em todas as tabelas. O cliente só lê o que é dele e o servidor Godot (chave secreta) escreve, pelas funções `srv_*`.
  O servidor confere o JWT do Supabase antes de agir.
- **Arquivos:** `docs/conta/supabase_schema.sql`, `docs/conta/supabase_checagens.sql` e `docs/conta/README.md`.
  **Aplicado em 2026-11-17 (T-453)** no projeto Chrome Dynasty e conferido com as checagens.
- **Muda no plano:**
  - **Google no PC pelo navegador** (opção 6 da seção b) fica barato, porque o Supabase faz o OAuth. É o login do PC aprovado em 2026-11-17, no lugar do "vincular com o celular" (opção 5);
  - os **estornos em tempo real** (opção B da seção d) ficam possíveis com uma Edge Function, sem servidor web nosso;
  - o servidor Godot continua o mesmo (corrida, ENet), só que passa a guardar a conta no Supabase em vez do SQLite.
- **Custo e risco:**
  - o plano grátis do Supabase pausa o projeto parado e não tem backup com volta no tempo, então antes de vender entra o plano pago;
  - é mais um serviço de terceiro (o trade-off da opção C).

---

## (d) Fluxo de compra com Google Play Billing

**Peças:**
- No celular: plugin oficial `godot-sdk-integrations/godot-google-play-billing` (Godot 4.2+, precisa do build com Gradle) ou um da comunidade com a biblioteca de cobrança v8.
- O Google exige a **Play Billing Library 8 ou mais nova** em apps novos e atualizações desde 2026. Confirmar qual versão o plugin escolhido usa (E1).
- No servidor: a **Google Play Developer API**, acessada com uma "conta de serviço" do Google Cloud (um arquivo de chave que fica só no VPS, nunca no APK).

### Compra (item permanente, por exemplo a americana)

```
Celular                         Google Play                  Nosso servidor
  │ 1 lista de preços ─────────►│ (preço em R$ vem do Google)    │
  │ 2 comprar('cab_americana',  │                                │
  │   conta = hash(account_id))►│ janela de pagamento do Google  │
  │◄──────── 3 recibo (token) ──│                                │
  │ 4 "confirme este recibo" ───┼───────────────────────────────►│
  │                             │◄── 5 pergunta: este token vale?│
  │                             │─── resposta (pago, produto) ──►│
  │                             │      6 grava compra + direito  │
  │                             │◄── 7 "reconhecido" (ack) ──────│
  │◄──────────────── 8 "liberado: cab:americana" ────────────────│
  │ 9 cadeado some, garagem atualiza                             │
```

O que o servidor confere no passo 5:
- o pacote é o nosso;
- o produto está no catálogo;
- o estado é **"comprado"** (não "pendente");
- o recibo **ainda não foi usado** (coluna `UNIQUE`);
- a "conta" anexada no passo 2 é a mesma que está pedindo;
- `is_test`: compra de teste só vale para conta `tester`, ou no servidor de teste.

Passos 6 e 7, na ordem certa:
1. Grava a compra e o direito numa **transação**.
2. Depois "reconhece" (acknowledge) no Google.
3. Se o reconhecimento falhar, uma tarefa repete. **O Google devolve o dinheiro sozinho se a compra não for reconhecida em 3 dias.**

Repetir é seguro: se o celular manda o mesmo recibo duas vezes (internet caiu), o servidor responde a mesma coisa e não duplica nada.

**Pagamento pendente (boleto e outros meios lentos):** o Google devolve "pendente". O jogo mostra "Pagamento em análise, o item chega quando o pagamento confirmar" e **não libera**. A confirmação chega de duas formas:
- o jogo pergunta ao Google a cada abertura (lista de compras do aparelho) e manda ao servidor;
- (opção B) o Google avisa o servidor na hora.

**Consumíveis (gemas, depois):**
1. O servidor confere e soma no `gem_ledger`.
2. Depois o item é "consumido" no Google, para poder ser comprado de novo.
3. O saldo de gemas **vive no servidor**. Offline, gema não se gasta.

### Reembolso e estorno
- O jogador pode pedir reembolso ao Google (nas primeiras horas é quase automático) ou contestar no cartão.
- **Como ficamos sabendo:**
  - **opção A:** o servidor consulta a lista de "compras anuladas" (Voided Purchases API) a cada 6 horas;
  - **opção B:** avisos em tempo real (Real-time Developer Notifications), que precisam de um endereço HTTPS.
- **O que fazemos:**
  - a compra vira `refunded` e o direito vira `revoked`;
  - na próxima conexão a cabine volta para a cara chata, com o aviso "Compra estornada: a cabine americana voltou para a loja";
  - a montagem da americana **fica guardada** (se comprar de novo, volta como estava).
- **Gemas estornadas:** o saldo pode ficar negativo. Nesse caso ele só bloqueia gastar gema até voltar a zero. Nada já usado é tomado de volta (tanque cheio, reparo feito).
  **Substituído na T-488 (2026-11-19, por sugestão aplicada com o OK do Marco):** o item **comprado** com gema estornada
  volta a ficar trancado (atalho de tempo já usado continua não sendo desfeito). Regra completa em `docs/LOJA_PROPOSTA.md`, seção 8.3.
- Contas com muitos estornos são marcadas no `audit_log` para olhar com calma (não banir automaticamente).

### Restaurar compras
1. **Caminho principal:** entrou com o Google no celular novo, então o servidor já sabe os direitos da conta. Nada a fazer.
2. **Botão "Restaurar compras"** (Opções > Conta, e também ao abrir o jogo):
   - o jogo pede ao Google a lista de itens permanentes da conta Google do aparelho e manda os recibos ao servidor;
   - recibo desconhecido é validado como uma compra nova;
   - recibo conhecido que pertence a **outra conta nossa** (era convidado no celular antigo) passa para a conta atual, no máximo 3 mudanças por ano, com registro no `audit_log`. Assim ninguém "empresta" a compra para vários amigos.

### PC (sem Google Play)
- **Recomendação: não vender no PC agora.** O PC entra na conta pelo vínculo com o celular e usa os direitos que a conta tem. O Google permite usar em outras plataformas o que foi comprado no Play.
- **Depois, se o PC crescer:**
  - Steam: na versão Steam, a compra dentro do jogo tem de ser pela carteira Steam;
  - loja web (Mercado Pago, Stripe, Pix), com o mesmo esquema de "recibo, servidor, direito";
  - **cuidado:** dentro do app Android não podemos citar nem linkar a loja de fora (regra de pagamentos do Google Play; conferir a regra vigente no Brasil antes).

---

## (e) Bloqueio no cliente e no servidor sem quebrar saves e perfis de teste

### Ideia central
- **Item pago** é qualquer coisa do catálogo com uma **chave de direito** (`cab:americana`).
- O jogo sabe **o que é pago** (catálogo, nos dados). Só o servidor sabe **quem tem** (tabela `entitlements`).
- O perfil no aparelho guarda **uma cópia** dos direitos, só para jogar offline. O cliente **nunca** escreve nessa cópia; ela só vem do servidor.

### No cliente (planejamento, nomes sugeridos)
- **Dados:**
  - `game/data/store/products/*.tres` (`ProductDef`: id do Play, tipo, o que entrega);
  - campo `premium_key` nos itens pagos. Na cabine, `CabCatalog` ganha a lista de cabines pagas (`americana` → `cab:americana`).
- **Código puro** (servidor também usa): `game/scripts/store/entitlements.gd`
  - `has(direitos, chave)`;
  - `usable_cab(id, direitos)` devolve a própria cabine se pode, senão a padrão.
- **Provedor de cobrança no mesmo modelo dos ganchos de hoje** (`AdProvider` e `GemProvider`):
  - `BillingProvider` com duas versões: `PlayBillingProvider` (Android) e `NoBillingProvider` (PC, editor, testes, sempre "indisponível");
  - o resto do jogo não sabe qual está rodando.
- **Garagem:**
  - a americana aparece com cadeado e o botão "Ver na loja";
  - a **prévia** (girar no palco) é livre, porque ver é o que vende (pergunta 5: test-drive numa corrida rápida?);
  - instalar sem direito: recusado com motivo, como hoje a `refusal_reason`.
- **Perfil:** `profile.entitlements = {keys: [...], as_of: data}`, que vem no `s_welcome`. Versão do save +1, com migração.

### No servidor
1. **`_sanitize_loadout`**:
   - hoje aceita qualquer cabine do cliente;
   - passa a aceitar só cabine grátis ou com direito ativo, senão troca pela padrão e anota no log;
   - os **outros jogadores veem** a americana de quem comprou: isso é bom, é vitrine.
2. **`sync_from_client`**:
   - **para de adotar o perfil inteiro do cliente**;
   - ignora `entitlements` e `owned_bodies` vindos do cliente;
   - o resto segue a regra de conferência por teto do `offline_log` (`ECONOMIA.md` 6). É pré-requisito de vender: hoje um perfil editado entra no servidor.
3. **Modo de teste (`Settings.dev_unlock`):** o servidor passa a **ignorar** de propósito (hoje `body_owned` também libera no servidor se o arquivo de opções do VPS estiver ligado). O modo de teste continua valendo **só offline**, como já diz a tela.
4. **Ações de perfil** (`on_action`): trocar de cabine para uma paga confere o direito; `buy_body` continua com ¥ (carroceria nunca é vendida por dinheiro real).

### Saves e perfis de teste
- **Perfis de teste do Marco e dos amigos** (você disse que são só de teste): contas com `role = 'tester'`, que **libera todo item pago** (`source = 'tester'`) no servidor de teste e no de produção. Um comando de administrador no servidor faz isso: `--grant=CONTA:chave` e `--role=CONTA:tester`.
- **Quem já usa a americana** no save local: na migração a montagem dela fica guardada (`builds.cab.americana`), o caminhão volta para a cara chata e aparece um aviso uma vez. Se a conta for `tester` ou ganhar `legacy`, volta sozinha (pergunta 8: dar `legacy` a quem já usava?).
- **Bots, rivais e `tools/net_test.sh`:** o servidor monta os bots e rivais e eles não passam pelo bloqueio (rival pode usar qualquer cabine). O bot de teste "Beto" usa uma conta `tester`. Os testes headless ganham um provedor falso de cobrança e um verificador falso do Google, com respostas gravadas: **nenhum teste fala com o Google de verdade**.
- **Offline:** vale a última cópia de direitos que veio do servidor. Editar o arquivo no aparelho libera a americana só **naquele aparelho, offline**. Online, o servidor corrige. É um risco aceito: é só visual e não passa para ninguém.

---

## (f) Catálogo proposto: grátis × pago

**Definição de "poder de corrida"** (o que dinheiro real **nunca** compra):
- tudo que entra na simulação (massa, torque, agilidade, capacidade, durabilidade, dano);
- tudo que vira ¥, Fama ou Destaque direto;
- tudo que libera rota, fase ou rival.

Item pago tem **Destaque 0 e peso 0**, ou é uma **"pele"** por cima de uma peça comprada com ¥: a peça continua dando o Destaque dela e a pele muda só a imagem.

| Categoria | Grátis (¥, Fama ou de início) | Pago (dinheiro real) | Observação |
| --- | --- | --- | --- |
| **Cabines** | Cara chata, Japonesa alta, Curta, HAYATE larga, HAYATE 4 faróis | **Americana** (permanente). Futuras cabines "de coleção", só se a americana vender (ver Meshy abaixo) | Cabine não entra na simulação (conferido: `scripts/sim/` não lê cabine) |
| **Carrocerias** | Baú pequeno (início); médio, longo, graneleira e Canter (¥/Fama, pergunta 3); homenagens (já com ¥ e Fama) | **Nunca** | Têm capacidade e massa: é progresso |
| **Peças de decoração (259)** | Todas, com ¥ | **Nunca a peça**; só "peles" sem Destaque (depois) | A peça tem peso, durabilidade e Destaque |
| **Motor, turbo, escape, pneus, freio-motor** | ¥ | **Nunca** | Poder de corrida puro |
| **Pinturas da cabine e do baú** | Cores lisas e paleta de hoje | Acabamentos especiais: perolado, camaleão, cromo colorido, degradê | Só visual |
| **Murais** | Os de hoje, com ¥ | "Pele de mural" de artista convidado, pacotes temáticos | Pele não muda o Destaque |
| **Luzes** | Padrões e cores de hoje | Padrões animados extras, cor de neon especial | Não pode atrapalhar a visão de quem vem atrás |
| **Som** | Buzinas e vozes de hoje | Pacotes de buzina (melodias) e vozes extras do motorista | O servidor já aceita buzina e voz do cliente porque é só som (T-173, T-276) |
| **Adesivos, placas, molduras de perfil, títulos** | Os de hoje | Pacotes temáticos | Só visual |
| **Atalhos de espera** | Esperar (sempre existe) e pagar com ¥ | Gemas (consumível) e anúncio com prêmio (ganchos já existem): encher o tanque, pular a oficina, recuperar o pagamento perdido | Teto por dia (sugestão: encher o tanque com gemas no máximo 2 vezes por dia; recuperar pagamento 1 vez); "recuperar pagamento" vira ¥, então merece o teto |
| **Passe de temporada** (depois) | Trilha grátis para todos | Trilha paga só de aparência + algumas gemas | Ganha nível correndo; pular nível com gemas é atalho de tempo |
| **VIP (assinatura, depois)** | — | Prêmio do anúncio sem ver anúncio (com o mesmo teto), um item de aparência por mês, mais espaços de modelo salvo (`presets`) | **Sem** bônus de ¥ ou de Fama |
| **Anúncios (depois)** | Só "assistir para ganhar", sempre opcional; sem anúncio forçado | — | Anúncio personalizado não pode ir para menores |
| **Caixa-surpresa (loot box / gacha)** | — | **Nunca** | Proibida no Brasil em jogo com provável acesso de menores (ECA Digital) e vai contra o jogo |

### Por que a americana (e não o baú pequeno) é a paga
1. **É só aparência.** Cabine não entra na simulação, então vender não quebra a regra de ouro. O baú pequeno tem capacidade de 6 t, que decide quais fretes o jogador pega: vender carroceria seria vender progresso.
2. **O baú pequeno é o começo natural.** É o menor (6 t), é o que todo motorista Dekotora tem no primeiro caminhão, e dá a meta de "crescer de caminhão" com o próprio esforço.
3. **A americana é a mais diferente:** capô comprido, cara de caminhão norte-americano. É "item de coleção" e não tira de ninguém a identidade Dekotora (as 5 cabines japonesas continuam grátis).
4. **Já está pronta e encaixada** nos 9 caminhões grandes (`docs/REPORT_ENCAIXE.md`): custo zero de arte para começar a vender.

**Antes de vender a americana (obrigatório):**
- **Licença do modelo.** A americana vem de um modelo de terceiros do Kenworth W990 (T-129), e a origem e a licença dos modelos de terceiros ainda esperam você (T-115). Vender exige licença que permita **uso comercial** num produto vendido.
- **Aparência de marca.** Mesmo sem logotipo, uma cabine muito parecida com um caminhão real pode incomodar o fabricante ("trade dress"). Isso fica mais delicado quando ela é vendida. Vale deixá-la um pouco mais "nossa" (grade, faróis, para-sol).
- **Encaixe de peças.** No caso medido das duplas do teto (canhões de luz + caixa no deque), a americana aceita 39 de 96 combinações; as japonesas, 96 de 96 (`docs/DECISOES.md`). Ela também não tem buzina na viseira e ainda há falha aberta (`deck_led_box` no tanque). Quem paga não pode ficar com **menos** Destaque possível. Uma tarefa de auditoria precisa garantir que em todo encaixe exista pelo menos uma peça de cada raridade que caiba.

### Cabines novas com a Meshy para vender: vale a pena?
**Agora, não.** Uma cabine nova custa muito mais do que o modelo:
- limpeza no Blender;
- medir os 33 encaixes nos 9 caminhões;
- interior da câmera de dentro (T-325);
- raio das rodas, adesivos, escada, grade, LOD;
- testes de sobreposição.

A americana passou por T-129, T-240, T-251, T-252, T-263, T-267, T-399 e T-408. Estimativa: **3 a 6 tarefas difíceis por cabine**, mais a sua revisão. Além disso, a licença de uso comercial da Meshy depende do plano em que o modelo foi gerado, e isso precisa ser conferido.

Itens pagos mais baratos de fazer: pinturas especiais, padrões de luz, buzinas, vozes, adesivos e peles de mural. Usam sistemas que já existem. Recomendo:
1. vender a americana e 1 ou 2 pacotes de pintura;
2. medir as vendas por alguns meses;
3. só então decidir uma cabine nova, já planejada como "lote" com os testes de encaixe desde o começo.

**Preços (sugestão para discutir, pergunta 2):**
- cabine americana R$ 9,99;
- pacote de pinturas R$ 4,99;
- pacote de buzinas R$ 2,99;
- gemas a partir de R$ 4,99.

O Google fica com uma taxa: 15% no primeiro US$ 1 milhão por ano no programa de taxa reduzida, em que é preciso se inscrever. Conferir no Console. Imposto: falar com contador.

---

## (g) Regras da Google Play e leis a observar (honesto: tudo isto precisa ser conferido nas páginas oficiais e, na parte de lei, com advogado)

| Tema | O que sabemos | O que precisa verificar |
| --- | --- | --- |
| **Compra dentro do app** | Item digital vendido dentro do app Android tem de passar pela cobrança do Google Play (com exceções em alguns países). Não pode citar nem linkar pagamento de fora no app | Regra atual para o Brasil (houve mudanças e processos sobre isso) |
| **Biblioteca de cobrança** | Versão 8 é o mínimo para apps novos e atualizações desde 2026; prazo da 8: 31/08/2027. A cada ~2 anos é preciso atualizar | Versão usada pelo plugin escolhido |
| **Conta de desenvolvedor** | Taxa única de US$ 25; verificação de identidade; contas pessoais novas precisam de um **teste fechado com pelo menos 12 testadores por 14 dias** antes de publicar | Regras atuais; se conta pessoal que vende tem o **endereço exibido** na loja (regra de "comerciante"); pessoa física ou MEI/CNPJ (pergunta 11) |
| **Perfil de pagamentos** | Necessário para vender; dados bancários e fiscais | Impostos no Brasil (contador) |
| **Nome do pacote** | `com.gdm.chromedynasty` (decidido pelo Marco em 2026-11-17, T-457) **não muda depois do primeiro envio** ao Play | Resolvido (pergunta 10) |
| **Política de privacidade** | Já existe um rascunho (`docs/POLITICA_PRIVACIDADE.md`), que diz "não mostra anúncios"; precisa citar conta, Google, compras e servidor | Reescrever junto com a etapa E9 |
| **Segurança dos dados** (formulário no Console) | Declarar o que coletamos: id da conta Google, nome exibido, progresso, compras, IP nos logs | Preencher certo; o Google confere |
| **Exclusão de conta** | App que cria conta tem de oferecer **excluir a conta dentro do app** e por um **link na web** (pode ser formulário ou e-mail). Desativar não conta; tem de apagar os dados | Texto atual da regra |
| **LGPD** | Coletar o mínimo (não guardamos e-mail nas nossas tabelas; o Supabase Auth guarda o e-mail de quem entra com Google); dizer para que serve; atender pedidos de acesso e exclusão; registro de compra pode ficar pelo prazo legal | Prazo de guarda fiscal; se precisamos de "encarregado" (agente de pequeno porte tem regras mais leves) |
| **Crianças e adolescentes** | **ECA Digital (Lei 15.211/2025), em vigor desde 17/03/2026:** proíbe caixas-surpresa em jogos para menores ou de **provável acesso** por eles; pede proteções por padrão. No Play, se o público-alvo incluir menores de 13, entram as regras de "Famílias" (anúncios certificados e outras limitações) | Classificação etária pretendida (a ficha da loja fala em 13+ ou 18+); o que o ECA Digital exige de um jogo como o nosso (verificação de idade? ferramentas para os pais?); **advogado** |
| **Contas compartilhadas e fraude** | Servidor valida todo recibo; recibo único; "conta" anexada à compra | — |

Regras que já seguimos ou vamos seguir:
- sem caixa-surpresa;
- preço sempre em reais, mostrado antes de comprar (vem do Google);
- nada de "oferta que acaba em 5 minutos" para pressionar;
- online só com amigos por código, sem chat aberto com estranhos;
- sem anúncio personalizado para menores.

---

## (h) Etapas de implementação (ordem, esforço, dependências)

Esforço em **sessões** (1 sessão ≈ uma tarefa média do coordenador, 2 a 4 horas). "Esp." = especialista.

| # | Etapa | Quem | Esforço | Depende de |
| --- | --- | --- | --- | --- |
| E0 | **Suas decisões** (perguntas abaixo) e coisas de fora do código: conta Play Console, perfil de pagamentos, nome do pacote, domínio para o servidor, licença da americana | Marco | calendário | — |
| E1 | **Teste técnico** (APK de teste no seu celular): build com Gradle ligado; plugin de cobrança (lista de preços de um produto de teste); plugin de login (Credential Manager ou PGS); `godot-sqlite` no servidor Linux; DTLS no ENet. Resultado: segue/não segue para cada peça | Esp. | 3–4 | E0 (conta Play e app criado no Console, mesmo sem publicar) |
| E2 | **Contas no servidor:** tabelas, convidado silencioso, sessão, DTLS, código de amigo; o servidor deixa de adotar o perfil do cliente (`sync_from_client`) e ignora o modo de teste; migração dos perfis JSON de teste para contas `tester`; `net_test` atualizado | Esp. | 5–7 | E1 |
| E3 | **Telas da primeira abertura** (boas-vindas, nome com sorteio e filtro, personagem, cabine, caminhão, cores, resumo) e Opções > Conta; tudo funciona offline; textos em `data/i18n` | Coordenador | 3–4 | E2 (o nome é conferido no servidor) |
| E4 | **Google no Android** + ligar convidado → Google + tela "qual progresso manter" | Esp. | 3–4 | E1, E2 |
| E5 | **PC: vincular com o celular** (código de 6 letras) | Coordenador | 1–2 | E2, E4 |
| E6 | **Direitos sem dinheiro ainda:** catálogo pago, cadeado na garagem, bloqueio no servidor, papel `tester`, comando `--grant`; dá para testar tudo sem o Google | Coordenador (+ Esp. na revisão do servidor) | 2–3 | E2 |
| E6b | **Auditoria da americana para venda** (encaixes, buzina, tanque; Destaque máximo igual ao das outras) | Esp. | 1–2 | — (pode correr em paralelo) |
| E7 | **Loja e Play Billing:** produto `cab_americana` no Console; tela da loja; compra → servidor valida na API do Google → grava → reconhece → libera; pendente; restaurar; testadores de licença (compra sem cobrar) | Esp. | 4–6 | E1, E6, E0 (perfil de pagamentos, conta de serviço) |
| E8 | **Estornos:** consulta das compras anuladas a cada 6 h, revogação, aviso ao jogador; tarefa que repete o "reconhecer" | Esp. | 1–2 | E7 |
| E9 | **Exclusão de conta** (no app e página web simples), política de privacidade nova, formulário de segurança de dados, termos de uso | Coordenador + ajudante + Marco | 2 | E2 |
| E10 | **Teste fechado** com ≥ 12 testadores por 14 dias (exigência para conta pessoal nova), corrigir o que aparecer, e só então publicar | Marco + todos | 2–4 semanas de calendário | E3–E9 |
| Depois | Gemas (consumível) ligadas aos ganchos `GemProvider`; anúncio com prêmio (`AdProvider`); passe; VIP (assinatura: provavelmente pedir a opção B, servidor com HTTPS); Google no PC pelo navegador | — | — | E7, E8 |

Total até vender a americana (E1 a E9): **~20 a 33 sessões**, mais o calendário do Google.
- E3 e E6 podem andar juntas depois da E2.
- E6b pode começar já.
- Nada disto precisa da economia nova ligada, mas os atalhos de espera pagos só fazem sentido com ela ligada (`combustivel`, `reparo_tempo`).

---

## (i) Riscos

| Risco | Chance | Efeito | Como reduzir |
| --- | --- | --- | --- |
| Build com Gradle ou plugins quebram o export Android | média | APK não sai | E1 primeiro, num APK de teste; guardar o export atual como plano de volta |
| Não existe plugin Godot bom para o Credential Manager | média | Atraso no login Google | Plugin pequeno nosso (Kotlin) ou PGS (oficial) como plano B |
| **Licença ou marca da americana** não permite vender | **a conferir** | Não dá para vender a americana | Resolver a T-115 antes; plano B: vender pacotes de pintura primeiro e escolher outro item "de coleção" |
| Americana aceita menos combinações de peça que as outras (ex.: duplas do teto 39/96) | alta (hoje) | Quem pagou fica pior: reclamação e reembolso | Etapa E6b antes de vender |
| Perfil editado no aparelho entra no servidor (hoje acontece) | alta se não mexer | Itens e dinheiro falsos online | E2 obrigatória antes de vender; direitos só da tabela do servidor |
| Modo de teste ligado no servidor libera tudo | baixa | Tudo grátis online | Servidor ignora `dev_unlock` (E2) |
| Recibo falso ou reaproveitado | média | Item de graça | Validação no Google + recibo único + conta anexada |
| Reembolso em massa ("compra, usa, pede o dinheiro") | baixa | Perda pequena | Revogação automática (E8); marcar contas repetidas |
| Servidor fora do ar | média | Não compra nem sincroniza | O offline continua; a compra fica "pendente" no Google e o jogo reenvia o recibo depois (até 3 dias para reconhecer) |
| Certificado do DTLS vence | média | Ninguém conecta | Renovação automática (Let's Encrypt) e alerta |
| Chave da conta de serviço do Google vaza | baixa | Alguém mexe nas compras pela API | Arquivo só no VPS, permissões mínimas no Console, nunca no Git nem no APK |
| Lei (LGPD, ECA Digital) ou regra do Play mal interpretada | média | App removido ou multa | Advogado antes do lançamento pago; seguir as regras conservadoras acima |
| Google muda regra ou biblioteca (a cada ~2 anos) | certa | Precisa atualizar | Reservar uma tarefa por ano |
| Jogador sente "pagar para ganhar" | baixa (catálogo só visual) | Má fama | Deixar escrito na loja: "só aparência"; nunca vender peça com Destaque |
| Convidado perde progresso ao trocar de celular | média | Frustração | Lembrete gentil para ligar ao Google (depois de algumas corridas e antes de comprar) |
| Escopo cresce (passe, VIP, anúncios juntos) | alta | Atraso em tudo | Ordem da seção (h); passe e VIP só depois de vender a americana |

---

## (j) Perguntas abertas para o Marco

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

---

## Fontes consultadas (2026-11-16)

- Plugin oficial de cobrança para Godot: [godot-sdk-integrations/godot-google-play-billing](https://github.com/godot-sdk-integrations/godot-google-play-billing) (Godot 4.2+, exige build com Gradle)
- Documentação Godot, compras no Android: [Android in-app purchases](https://docs.godotengine.org/en/4.4/tutorials/platform/android/android_in_app_purchases.html)
- Prazos da biblioteca de cobrança: [Play Billing deprecation FAQ](https://developer.android.com/google/play/billing/deprecation-faq)
- Login antigo do Google descontinuado: [Migrate from legacy Google Sign-In](https://developer.android.com/identity/sign-in/legacy-gsi-migration)
- Plugin Play Games para Godot: [Google Play Games Services for Godot](https://store.godotengine.org/asset/jacob-ibanez-sanchez/google-play-games-services-for-godot/)
- Acesso do servidor ao Play Games: [Server-side access to Google Play Games Services](https://developer.android.com/games/pgs/android/server-access)
- Exclusão de conta no Google Play: [Account deletion requirements](https://support.google.com/googleplay/android-developer/answer/13327111)
- ECA Digital: [Agência Senado, 17/03/2026](https://www12.senado.leg.br/noticias/materias/2026/03/17/eca-digital-para-protecao-on-line-de-criancas-e-adolescentes-entra-em-vigor) e [Machado Meyer](https://www.machadomeyer.com.br/pt/inteligencia-juridica/publicacoes-ij/direito-digital/estatuto-digital-da-crianca-e-do-adolescente-lei-n-15-211-2025-entra-em-vigor-em-17-de-marco-de-2026)
