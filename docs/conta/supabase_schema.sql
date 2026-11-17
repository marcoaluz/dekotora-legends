-- =====================================================================================
-- Chrome Dynasty: Truck Dekotora — conta, save, loja, gemas e configuração no Supabase
-- T-441 (2026-11-16) · PROPOSTA (opção B com Supabase, pendente do OK do Marco)
-- Banco: Supabase (PostgreSQL 17). Plano de origem: docs/CONTA_LOJA.md seção (c).
--
-- COMO USAR: cole o arquivo INTEIRO no SQL Editor do Supabase e clique em Run.
-- Pode rodar de novo: tudo é "if not exists" / "or replace" / "on conflict do nothing".
-- Roda numa transação só: se der erro no meio, nada fica pela metade.
--
-- REGRAS DE SEGURANÇA DESTE ARQUIVO
--  * Identidade = auth.users (Supabase Auth: Google e convidado anônimo). Sem senha nem sessão nossa.
--  * RLS ligada em TODAS as tabelas. O cliente (chave publicável + JWT do jogador) só LÊ o que é dele.
--  * Nenhuma tabela aceita INSERT/UPDATE/DELETE do cliente. Save, direitos, compras e gemas são
--    escritos só pelo servidor Godot com a chave secreta (papel service_role), pelas funções srv_*.
--  * Funções: search_path = '' (vazio) e nomes sempre com o schema. As poucas SECURITY DEFINER
--    usam só auth.uid() (nunca um id vindo de parâmetro).
--  * Leitura pública: só nome + #número + personagem (view public_players) e o catálogo/config públicos.
--  * O gatilho de cadastro NÃO lê raw_user_meta_data (o cliente controla esse campo) e não guarda e-mail.
-- =====================================================================================

begin;

-- -------------------------------------------------------------------------------------
-- 0. Schema "private": funções internas, fora da API (o PostgREST só expõe "public").
-- -------------------------------------------------------------------------------------
create schema if not exists private;
revoke all on schema private from public;
revoke all on schema private from anon, authenticated;
grant usage on schema private to service_role;

-- Ajudantes que não dependem de tabelas (precisam existir antes dos defaults).
create or replace function private.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end
$$;

-- Tabelas "extrato" (gemas, auditoria): nunca se edita uma linha. A única exceção é o
-- user_id virar NULL quando a conta é apagada (ON DELETE SET NULL também é um UPDATE).
create or replace function private.forbid_update()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if old.user_id is not null and new.user_id is null
     and (to_jsonb(new) - 'user_id') = (to_jsonb(old) - 'user_id') then
    return new;
  end if;
  raise exception 'a tabela %.% só aceita novas linhas (append-only)', tg_table_schema, tg_table_name
    using errcode = 'insufficient_privilege';
end
$$;

-- Código de amigo: 8 caracteres, mesmo alfabeto do código de jogador de hoje (sem 0/O/1/I).
create or replace function private.random_friend_code()
returns text
language sql
volatile
set search_path = ''
as $$
  select string_agg(substr('ABCDEFGHJKLMNPQRSTUVWXYZ23456789', 1 + floor(random() * 32)::int, 1), '')
  from generate_series(1, 8)
$$;

create or replace function private.random_name_tag()
returns smallint
language sql
volatile
set search_path = ''
as $$
  select (1 + floor(random() * 9999))::smallint
$$;

-- "  Tigre   de Osaka " -> "Tigre de Osaka"
create or replace function private.normalize_name(p_name text)
returns text
language sql
immutable
set search_path = ''
as $$
  select regexp_replace(btrim(coalesce(p_name, '')), '\s+', ' ', 'g')
$$;

-- -------------------------------------------------------------------------------------
-- 1. Tabelas
-- -------------------------------------------------------------------------------------

-- 1.1 Perfil do jogador: uma linha por usuário do Supabase Auth (criada pelo gatilho de cadastro).
create table if not exists public.player_profiles (
  user_id            uuid primary key references auth.users (id) on delete cascade,
  display_name       text not null default 'Jogador',
  name_tag           smallint not null default (1 + floor(random() * 9999))::smallint,
  friend_code        text not null unique default private.random_friend_code(),
  legacy_player_code text unique,
  role               text not null default 'player',
  status             text not null default 'active',
  protagonist        text,
  starting_cab       text not null default 'chata',
  starting_body      text not null default 'leve',
  onboarded_at       timestamptz,
  name_change_count  integer not null default 0,
  name_changed_at    timestamptz,
  merged_into        uuid references auth.users (id) on delete set null,
  merged_at          timestamptz,
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now(),
  constraint player_profiles_name_len    check (char_length(display_name) between 3 and 16),
  constraint player_profiles_name_chars  check (display_name = btrim(display_name)
                                               and display_name !~ '\s{2,}'
                                               and display_name !~ '[[:cntrl:]#@<>"\\/]'),
  constraint player_profiles_tag_range   check (name_tag between 1 and 9999),
  constraint player_profiles_friend_fmt  check (friend_code ~ '^[A-Z2-9]{8}$'),
  constraint player_profiles_legacy_fmt  check (legacy_player_code is null or legacy_player_code ~ '^[A-Z2-9]{8}$'),
  constraint player_profiles_role_chk    check (role in ('player', 'tester', 'admin')),
  constraint player_profiles_status_chk  check (status in ('active', 'deletion_pending', 'banned', 'merged')),
  constraint player_profiles_prota_chk   check (protagonist is null or protagonist in ('male_protagonist', 'female_protagonist')),
  constraint player_profiles_cab_fmt     check (starting_cab ~ '^[a-z0-9_]{1,32}$'),
  constraint player_profiles_body_fmt    check (starting_body ~ '^[a-z0-9_]{1,32}$'),
  constraint player_profiles_merge_chk   check ((status = 'merged') = (merged_at is not null)),
  constraint player_profiles_not_self    check (merged_into is null or merged_into <> user_id),
  constraint player_profiles_changes_chk check (name_change_count >= 0)
);
comment on table public.player_profiles is
  'Perfil público-mínimo do jogador (nome #número, personagem, cabine/caminhão iniciais, papel). Escrita só pelo servidor.';

-- "Tigre de Osaka #4821" é único (sem diferença de maiúsculas) entre quem já terminou o cadastro.
create unique index if not exists player_profiles_name_tag_uq
  on public.player_profiles (lower(display_name), name_tag)
  where onboarded_at is not null and status <> 'merged';
create index if not exists player_profiles_merged_into_idx
  on public.player_profiles (merged_into) where merged_into is not null;
create index if not exists player_profiles_status_idx
  on public.player_profiles (status) where status <> 'active';

-- 1.2 Save (o JSON do GameState de hoje), por conta. Só o servidor grava, depois de conferir.
create table if not exists public.player_saves (
  user_id       uuid primary key references public.player_profiles (user_id) on delete cascade,
  rev           bigint not null default 0,
  save_version  integer not null default 0,
  profile       jsonb not null default '{}'::jsonb,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  constraint player_saves_rev_chk      check (rev >= 0),
  constraint player_saves_version_chk  check (save_version >= 0),
  constraint player_saves_object_chk   check (jsonb_typeof(profile) = 'object'),
  constraint player_saves_size_chk     check (octet_length(profile::text) <= 1048576),
  constraint player_saves_no_ent_chk   check (not (profile ? 'entitlements'))
);
comment on table public.player_saves is
  'Save do jogo (JSON do GameState) com rev. Direitos de compra NUNCA ficam aqui (ficam em entitlements).';

-- 1.3 Catálogo: o id é o mesmo cadastrado no Google Play Console.
create table if not exists public.products (
  product_id      text primary key,
  kind            text not null,
  active          boolean not null default false,
  title_key       text not null,
  sort_order      integer not null default 100,
  price_hint_brl  numeric(10, 2),
  price_status    text not null default 'a_confirmar',
  notes           text,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  constraint products_id_fmt          check (product_id ~ '^[a-z0-9][a-z0-9_.]{1,98}$'),
  constraint products_kind_chk        check (kind in ('permanent', 'consumable', 'subscription')),
  constraint products_title_fmt       check (title_key ~ '^[a-z0-9_.]{1,80}$'),
  constraint products_price_chk       check (price_hint_brl is null or price_hint_brl > 0),
  constraint products_price_status    check (price_status in ('a_confirmar', 'confirmado'))
);
comment on table public.products is
  'Produtos da loja. price_hint_brl é só referência interna: o preço real vem do Google Play.';

-- O que cada produto entrega. 'gems' = gemas (vai para o extrato); o resto vira direito.
create table if not exists public.product_grants (
  product_id      text not null references public.products (product_id) on delete cascade,
  entitlement_key text not null,
  quantity        integer not null default 1,
  primary key (product_id, entitlement_key),
  constraint product_grants_key_fmt check (entitlement_key ~ '^[a-z0-9_]+(:[a-z0-9_]+)*$'),
  constraint product_grants_qty_chk check (quantity between 1 and 1000000)
);

-- 1.4 Compras: uma linha por recibo (purchase token) do Google. Nunca se apaga.
create table if not exists public.purchases (
  purchase_id            bigint generated always as identity primary key,
  user_id                uuid references public.player_profiles (user_id) on delete set null,
  store                  text not null default 'google_play',
  product_id             text not null references public.products (product_id),
  purchase_token         text not null,
  order_id               text,
  obfuscated_account_id  text,
  state                  text not null,
  is_test                boolean not null default false,
  quantity               integer not null default 1,
  price_micros           bigint,
  currency               text,
  purchased_at           timestamptz,
  verified_at            timestamptz,
  acknowledged_at        timestamptz,
  consumed_at            timestamptz,
  refunded_at            timestamptz,
  google_raw             jsonb,
  created_at             timestamptz not null default now(),
  updated_at             timestamptz not null default now(),
  constraint purchases_token_uq     unique (purchase_token),
  constraint purchases_token_len    check (char_length(purchase_token) between 8 and 4096),
  constraint purchases_store_chk    check (store in ('google_play')),
  constraint purchases_state_chk    check (state in ('pending', 'verified', 'acknowledged', 'consumed', 'refunded', 'canceled')),
  constraint purchases_qty_chk      check (quantity between 1 and 100),
  constraint purchases_price_chk    check (price_micros is null or price_micros >= 0),
  constraint purchases_currency_fmt check (currency is null or currency ~ '^[A-Z]{3}$')
);
comment on table public.purchases is
  'Extrato de compras (um recibo do Google = uma linha; recibo único = idempotência). Escrita só pelo servidor.';
create index if not exists purchases_user_idx    on public.purchases (user_id, created_at desc);
create index if not exists purchases_open_idx    on public.purchases (state) where state in ('pending', 'verified');
create index if not exists purchases_order_idx   on public.purchases (order_id) where order_id is not null;
create index if not exists purchases_product_idx on public.purchases (product_id);

-- 1.5 Direitos (entitlements): é ISTO que o jogo e o servidor consultam para liberar item pago.
create table if not exists public.entitlements (
  entitlement_id  bigint generated always as identity primary key,
  user_id         uuid not null references public.player_profiles (user_id) on delete cascade,
  entitlement_key text not null,
  source          text not null,
  purchase_id     bigint references public.purchases (purchase_id),
  status          text not null default 'active',
  granted_at      timestamptz not null default now(),
  revoked_at      timestamptz,
  revoke_reason   text,
  note            text,
  updated_at      timestamptz not null default now(),
  constraint entitlements_key_fmt     check (entitlement_key ~ '^[a-z0-9_]+(:[a-z0-9_]+)*$' and entitlement_key <> 'gems'),
  constraint entitlements_source_chk  check (source in ('purchase', 'tester', 'legacy', 'gift', 'pass', 'admin')),
  constraint entitlements_purch_chk   check ((source = 'purchase') = (purchase_id is not null)),
  constraint entitlements_status_chk  check (status in ('active', 'revoked')),
  constraint entitlements_revoke_chk  check ((status = 'revoked') = (revoked_at is not null)),
  constraint entitlements_reason_chk  check (revoke_reason is null or revoke_reason in ('refund', 'chargeback', 'canceled', 'admin', 'merge'))
);
comment on table public.entitlements is
  'Direitos de uso de itens pagos (ex.: cab:americana). Escrita só pelo servidor.';
create unique index if not exists entitlements_purchase_key_uq
  on public.entitlements (purchase_id, entitlement_key) where purchase_id is not null;
create unique index if not exists entitlements_user_key_source_uq
  on public.entitlements (user_id, entitlement_key, source) where purchase_id is null and status = 'active';
create index if not exists entitlements_user_active_idx
  on public.entitlements (user_id) where status = 'active';

-- 1.6 Gemas: extrato (entradas e saídas). Saldo = soma. Só cresce (append-only).
create table if not exists public.gem_ledger (
  entry_id        bigint generated always as identity primary key,
  user_id         uuid not null references public.player_profiles (user_id) on delete cascade,
  delta           integer not null,
  reason          text not null,
  purchase_id     bigint references public.purchases (purchase_id),
  idempotency_key text not null,
  note            text,
  created_at      timestamptz not null default now(),
  constraint gem_ledger_idem_uq     unique (idempotency_key),
  constraint gem_ledger_delta_chk   check (delta <> 0 and delta between -1000000 and 1000000),
  constraint gem_ledger_reason_chk  check (reason in ('purchase', 'refund', 'refuel', 'rush_repair', 'recover_pay',
                                                      'pass', 'gift', 'admin_adjust', 'merge_in', 'merge_out')),
  constraint gem_ledger_idem_len    check (char_length(idempotency_key) between 3 and 200)
);
comment on table public.gem_ledger is
  'Extrato de gemas (+compra, -gasto, -estorno). Saldo = soma. Escrita só pelo servidor; nunca se edita linha.';
create index if not exists gem_ledger_user_idx on public.gem_ledger (user_id, created_at desc);
create index if not exists gem_ledger_purchase_idx on public.gem_ledger (purchase_id) where purchase_id is not null;

-- 1.7 Pedidos de exclusão de conta (Google Play + LGPD). O pedido sobrevive à exclusão (user_id vira NULL).
create table if not exists public.account_deletion_requests (
  request_id    bigint generated always as identity primary key,
  user_id       uuid references public.player_profiles (user_id) on delete set null,
  via           text not null,
  status        text not null default 'pending',
  requested_at  timestamptz not null default now(),
  canceled_at   timestamptz,
  done_at       timestamptz,
  note          text,
  constraint adr_via_chk     check (via in ('app', 'web', 'email', 'admin')),
  constraint adr_status_chk  check (status in ('pending', 'canceled', 'done')),
  constraint adr_dates_chk   check ((status = 'canceled') = (canceled_at is not null)
                                    and (status = 'done') = (done_at is not null))
);
comment on table public.account_deletion_requests is
  'Pedidos de exclusão de conta. O servidor apaga o usuário no Auth depois do prazo e marca done.';
create unique index if not exists adr_one_pending_uq
  on public.account_deletion_requests (user_id) where status = 'pending';
create index if not exists adr_pending_idx
  on public.account_deletion_requests (requested_at) where status = 'pending';

-- 1.8 Auditoria (quem fez o quê). Sem dado pessoal no "detail" (nada de e-mail, IP ou token).
create table if not exists public.audit_log (
  log_id   bigint generated always as identity primary key,
  at       timestamptz not null default now(),
  user_id  uuid references public.player_profiles (user_id) on delete set null,
  actor    text not null default 'server',
  action   text not null,
  detail   jsonb not null default '{}'::jsonb,
  constraint audit_actor_chk  check (actor in ('server', 'client', 'trigger', 'admin')),
  constraint audit_action_fmt check (action ~ '^[a-z0-9_.]{2,60}$'),
  constraint audit_detail_obj check (jsonb_typeof(detail) = 'object')
);
comment on table public.audit_log is 'Diário de auditoria. Ninguém do lado do cliente lê.';
create index if not exists audit_log_user_idx   on public.audit_log (user_id, at desc);
create index if not exists audit_log_action_idx on public.audit_log (action, at desc);

-- 1.9 Configuração do jogo (chave/valor). is_public = o cliente pode ler (até sem login).
create table if not exists public.game_config (
  key          text primary key,
  value        jsonb not null,
  is_public    boolean not null default false,
  description  text,
  updated_at   timestamptz not null default now(),
  constraint game_config_key_fmt check (key ~ '^[a-z0-9_]+(\.[a-z0-9_]+)*$')
);
comment on table public.game_config is
  'Configuração do jogo (manutenção, versão mínima, interruptores). Edite pelo Table Editor; cliente só lê is_public.';

-- -------------------------------------------------------------------------------------
-- 2. Funções internas (schema private; só service_role e as funções do próprio banco usam)
-- -------------------------------------------------------------------------------------

create or replace function private.config(p_key text, p_default jsonb default null)
returns jsonb
language sql
stable
set search_path = ''
as $$
  select coalesce((select c.value from public.game_config c where c.key = p_key), p_default)
$$;

create or replace function private.audit(p_user uuid, p_actor text, p_action text, p_detail jsonb default '{}'::jsonb)
returns void
language sql
set search_path = ''
as $$
  insert into public.audit_log (user_id, actor, action, detail)
  values (p_user, p_actor, p_action, coalesce(p_detail, '{}'::jsonb))
$$;

-- Chaves de direito ativas da conta. Papel tester/admin recebe todas as chaves do catálogo (menos gemas).
create or replace function private.entitlement_keys(p_user uuid)
returns text[]
language sql
stable
set search_path = ''
as $$
  select coalesce(array_agg(distinct s.k order by s.k), '{}'::text[])
  from (
    select e.entitlement_key as k
      from public.entitlements e
     where e.user_id = p_user and e.status = 'active'
    union
    select g.entitlement_key
      from public.product_grants g
     where g.entitlement_key <> 'gems'
       and exists (select 1 from public.player_profiles p
                    where p.user_id = p_user and p.role in ('tester', 'admin'))
  ) s
$$;

create or replace function private.gem_balance(p_user uuid)
returns bigint
language sql
stable
set search_path = ''
as $$
  select coalesce(sum(l.delta), 0)::bigint from public.gem_ledger l where l.user_id = p_user
$$;

-- Cria o perfil de um usuário (tenta outro código de amigo se sortear um repetido).
create or replace function private.create_profile(p_user uuid)
returns boolean
language plpgsql
set search_path = ''
as $$
declare
  v_try integer := 0;
begin
  loop
    begin
      insert into public.player_profiles (user_id, friend_code)
      values (p_user, private.random_friend_code())
      on conflict (user_id) do nothing;
      return found;
    exception when unique_violation then
      v_try := v_try + 1;
      if v_try >= 10 then
        raise;
      end if;
    end;
  end loop;
end
$$;

-- Gatilho de cadastro: roda quando o Supabase Auth cria um usuário (Google ou convidado anônimo).
-- SECURITY DEFINER porque quem insere em auth.users é o papel do Auth, que não escreve em public.
-- Segurança: não lê raw_user_meta_data (o cliente controla), não copia e-mail/foto e nunca derruba
-- o cadastro (se falhar, só avisa; o servidor cria depois com srv_ensure_profile).
create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  begin
    perform private.create_profile(new.id);
    perform private.audit(new.id, 'trigger', 'account.created',
                          jsonb_build_object('anonymous', coalesce(new.is_anonymous, false)));
  exception when others then
    raise warning 'handle_new_user: perfil não criado para %: %', new.id, sqlerrm;
  end;
  return new;
end
$$;

-- Troca o nome e escolhe o #número. Primeiro tenta manter o número atual; se "nome #número" já
-- existir, sorteia outro. p_count_change: conta como troca (regra de 1 grátis e depois a cada N dias).
-- p_onboarding: marca o fim do cadastro na mesma escrita (o nome só fica "único" a partir daí).
-- O filtro de palavrões e a lista de letras permitidas ficam no servidor Godot (antes de chamar).
create or replace function private.apply_display_name(
  p_user uuid, p_name text, p_count_change boolean, p_force boolean, p_onboarding boolean)
returns jsonb
language plpgsql
set search_path = ''
as $$
declare
  v_rules    jsonb := private.config('name.rules', '{"min": 3, "max": 16, "change_cooldown_days": 30}'::jsonb);
  v_name     text := private.normalize_name(p_name);
  v_prof     public.player_profiles%rowtype;
  v_cooldown interval;
  v_try      integer := 0;
  v_tag      smallint;
begin
  select * into v_prof from public.player_profiles where user_id = p_user for update;
  if not found then
    return jsonb_build_object('ok', false, 'error', 'no_profile');
  end if;
  if char_length(v_name) < coalesce((v_rules ->> 'min')::int, 3)
     or char_length(v_name) > least(coalesce((v_rules ->> 'max')::int, 16), 16) then
    return jsonb_build_object('ok', false, 'error', 'name_length');
  end if;
  if v_name ~ '[[:cntrl:]#@<>"\\/]' then
    return jsonb_build_object('ok', false, 'error', 'name_chars');
  end if;
  v_cooldown := make_interval(days => coalesce((v_rules ->> 'change_cooldown_days')::int, 30));
  if p_count_change and not p_force and v_prof.name_change_count > 0
     and v_prof.name_changed_at is not null and v_prof.name_changed_at + v_cooldown > now() then
    return jsonb_build_object('ok', false, 'error', 'name_cooldown',
                              'next_change_at', v_prof.name_changed_at + v_cooldown);
  end if;
  loop
    v_tag := case when v_try = 0 then v_prof.name_tag else private.random_name_tag() end;
    begin
      update public.player_profiles
         set display_name      = v_name,
             name_tag          = v_tag,
             name_change_count = name_change_count + case when p_count_change then 1 else 0 end,
             name_changed_at   = case when p_count_change then now() else name_changed_at end,
             onboarded_at      = case when p_onboarding then coalesce(onboarded_at, now()) else onboarded_at end
       where user_id = p_user;
      exit;
    exception when unique_violation then
      v_try := v_try + 1;
      if v_try >= 40 then
        return jsonb_build_object('ok', false, 'error', 'name_full');
      end if;
    end;
  end loop;
  return jsonb_build_object('ok', true, 'display_name', v_name, 'name_tag', v_tag);
end
$$;

-- Entrega o que o produto dá (direitos e/ou gemas). Idempotente: repetir não duplica.
create or replace function private.grant_purchase(p_purchase_id bigint)
returns void
language plpgsql
set search_path = ''
as $$
declare
  v_p public.purchases%rowtype;
  g   record;
begin
  select * into v_p from public.purchases where purchase_id = p_purchase_id;
  if not found or v_p.user_id is null then
    return;
  end if;
  for g in
    select pg.entitlement_key, pg.quantity from public.product_grants pg where pg.product_id = v_p.product_id
  loop
    if g.entitlement_key = 'gems' then
      insert into public.gem_ledger (user_id, delta, reason, purchase_id, idempotency_key)
      values (v_p.user_id, g.quantity * v_p.quantity, 'purchase', v_p.purchase_id, 'purchase:' || v_p.purchase_id)
      on conflict (idempotency_key) do nothing;
    else
      insert into public.entitlements (user_id, entitlement_key, source, purchase_id)
      values (v_p.user_id, g.entitlement_key, 'purchase', v_p.purchase_id)
      on conflict (purchase_id, entitlement_key) where purchase_id is not null do nothing;
    end if;
  end loop;
end
$$;

-- -------------------------------------------------------------------------------------
-- 3. Funções do SERVIDOR (srv_*): só a chave secreta (service_role) executa.
--    Cada chamada RPC é uma transação: grava compra + direito juntos ou nada.
--    Respondem jsonb {"ok": true|false, "error": "<código>", ...} para o Godot ler fácil.
--    O servidor Godot já conferiu o JWT do jogador ANTES (p_user = sub do token conferido).
-- -------------------------------------------------------------------------------------

-- Garante que o perfil existe (plano B se o gatilho de cadastro tiver falhado).
create or replace function public.srv_ensure_profile(p_user uuid)
returns jsonb
language plpgsql
set search_path = ''
as $$
begin
  perform private.create_profile(p_user);
  return jsonb_build_object('ok', true);
exception when foreign_key_violation then
  return jsonb_build_object('ok', false, 'error', 'no_user');
end
$$;

-- Tudo o que o servidor precisa no "s_welcome": perfil, rev do save, direitos e gemas.
create or replace function public.srv_get_account(p_user uuid)
returns jsonb
language sql
stable
set search_path = ''
as $$
  select case when p.user_id is null then jsonb_build_object('ok', false, 'error', 'no_profile')
  else jsonb_build_object(
    'ok', true,
    'display_name', p.display_name, 'name_tag', p.name_tag, 'friend_code', p.friend_code,
    'role', p.role, 'status', p.status, 'protagonist', p.protagonist,
    'starting_cab', p.starting_cab, 'starting_body', p.starting_body,
    'onboarded', p.onboarded_at is not null,
    'save_rev', coalesce((select s.rev from public.player_saves s where s.user_id = p.user_id), 0),
    'entitlements', to_jsonb(private.entitlement_keys(p.user_id)),
    'gems', private.gem_balance(p.user_id),
    'deletion_pending', exists (select 1 from public.account_deletion_requests r
                                 where r.user_id = p.user_id and r.status = 'pending'))
  end
  from (select 1) dummy
  left join public.player_profiles p on p.user_id = p_user
$$;

-- Fim do cadastro: nome, personagem, cabine e caminhão. Cabine paga só com direito.
create or replace function public.srv_complete_onboarding(
  p_user uuid, p_name text, p_protagonist text, p_cab text, p_body text)
returns jsonb
language plpgsql
set search_path = ''
as $$
declare
  v_prof     public.player_profiles%rowtype;
  v_defaults jsonb := private.config('onboarding.defaults', '{}'::jsonb);
  v_premium  jsonb := private.config('catalog.premium_cabs', '{}'::jsonb);
  v_res      jsonb;
begin
  select * into v_prof from public.player_profiles where user_id = p_user for update;
  if not found then
    return jsonb_build_object('ok', false, 'error', 'no_profile');
  end if;
  if v_prof.onboarded_at is not null then
    return jsonb_build_object('ok', false, 'error', 'already_onboarded');
  end if;
  if p_protagonist is null or not coalesce(v_defaults -> 'protagonists', '[]'::jsonb) ? p_protagonist then
    return jsonb_build_object('ok', false, 'error', 'bad_protagonist');
  end if;
  if p_cab is null or not coalesce(v_defaults -> 'cabs', '[]'::jsonb) ? p_cab then
    return jsonb_build_object('ok', false, 'error', 'bad_cab');
  end if;
  if v_premium ? p_cab and not ((v_premium ->> p_cab) = any (private.entitlement_keys(p_user))) then
    return jsonb_build_object('ok', false, 'error', 'cab_locked');
  end if;
  if p_body is null or not coalesce(v_defaults -> 'start_bodies', '[]'::jsonb) ? p_body then
    return jsonb_build_object('ok', false, 'error', 'body_not_allowed');
  end if;
  v_res := private.apply_display_name(p_user, p_name, false, false, true);
  if not (v_res ->> 'ok')::boolean then
    return v_res;
  end if;
  update public.player_profiles
     set protagonist = p_protagonist, starting_cab = p_cab, starting_body = p_body
   where user_id = p_user;
  perform private.audit(p_user, 'server', 'account.onboarded',
                        jsonb_build_object('cab', p_cab, 'body', p_body, 'protagonist', p_protagonist));
  return v_res;
end
$$;

-- Trocar o nome depois do cadastro (1 grátis, depois 1 a cada N dias; p_force = suporte).
create or replace function public.srv_set_display_name(p_user uuid, p_name text, p_force boolean default false)
returns jsonb
language plpgsql
set search_path = ''
as $$
declare
  v_res jsonb;
begin
  if not exists (select 1 from public.player_profiles where user_id = p_user and onboarded_at is not null) then
    return jsonb_build_object('ok', false, 'error', 'not_onboarded');
  end if;
  v_res := private.apply_display_name(p_user, p_name, true, p_force, false);
  if (v_res ->> 'ok')::boolean then
    perform private.audit(p_user, 'server', 'account.renamed', jsonb_build_object('forced', p_force));
  end if;
  return v_res;
end
$$;

-- Gravar o save JÁ CONFERIDO pelo servidor. "Comparar e trocar": só grava se o rev do banco
-- ainda for p_base_rev (assim duas gravações ao mesmo tempo não se atropelam). Novo rev = base + 1.
create or replace function public.srv_put_save(
  p_user uuid, p_base_rev bigint, p_save_version integer, p_profile jsonb)
returns jsonb
language plpgsql
set search_path = ''
as $$
declare
  v_profile jsonb := coalesce(p_profile, '{}'::jsonb) - 'entitlements';
  v_rev     bigint;
begin
  if jsonb_typeof(v_profile) is distinct from 'object' or p_base_rev is null or p_base_rev < 0 then
    return jsonb_build_object('ok', false, 'error', 'bad_args');
  end if;
  insert into public.player_saves as s (user_id, rev, save_version, profile)
  values (p_user, p_base_rev + 1, p_save_version, v_profile)
  on conflict (user_id) do update
     set rev = excluded.rev, save_version = excluded.save_version, profile = excluded.profile
   where s.rev = p_base_rev
  returning s.rev into v_rev;
  if v_rev is null then
    select s.rev into v_rev from public.player_saves s where s.user_id = p_user;
    return jsonb_build_object('ok', false, 'error', 'rev_conflict', 'rev', v_rev);
  end if;
  return jsonb_build_object('ok', true, 'rev', v_rev);
exception
  when foreign_key_violation then
    return jsonb_build_object('ok', false, 'error', 'no_profile');
  when check_violation then
    return jsonb_build_object('ok', false, 'error', 'save_invalid_or_too_large');
end
$$;

-- Registrar um recibo do Google JÁ CONFERIDO na Google Play Developer API.
-- p_state: 'pending' (pagamento em análise, não libera) ou 'verified' (pago: libera).
-- Mandar o mesmo recibo de novo é seguro: devolve a mesma resposta e não duplica nada.
create or replace function public.srv_record_purchase(
  p_user uuid, p_product_id text, p_purchase_token text, p_state text,
  p_order_id text default null, p_obfuscated_account_id text default null,
  p_is_test boolean default false, p_quantity integer default 1,
  p_price_micros bigint default null, p_currency text default null,
  p_purchased_at timestamptz default null, p_google_raw jsonb default null)
returns jsonb
language plpgsql
set search_path = ''
as $$
declare
  v_prof public.player_profiles%rowtype;
  v_kind text;
  v_p    public.purchases%rowtype;
  v_new  boolean := false;
begin
  if p_state is null or p_state not in ('pending', 'verified') then
    raise exception 'p_state deve ser pending ou verified' using errcode = '22023';
  end if;
  if p_purchase_token is null then
    raise exception 'p_purchase_token é obrigatório' using errcode = '22023';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('purchase:' || p_purchase_token, 0));

  select * into v_prof from public.player_profiles where user_id = p_user;
  if not found then
    return jsonb_build_object('ok', false, 'error', 'no_profile');
  end if;
  if v_prof.status in ('banned', 'merged') then
    return jsonb_build_object('ok', false, 'error', 'account_' || v_prof.status);
  end if;
  select pr.kind into v_kind from public.products pr where pr.product_id = p_product_id;
  if v_kind is null then
    return jsonb_build_object('ok', false, 'error', 'unknown_product');
  end if;
  if p_is_test
     and v_prof.role not in ('tester', 'admin')
     and not coalesce((private.config('store.test_purchases', '{}'::jsonb) ->> 'accept_from_anyone')::boolean, false) then
    perform private.audit(p_user, 'server', 'purchase.refused_test', jsonb_build_object('product_id', p_product_id));
    return jsonb_build_object('ok', false, 'error', 'test_purchase_not_allowed');
  end if;

  select * into v_p from public.purchases where purchase_token = p_purchase_token for update;
  if found then
    if v_p.user_id is distinct from p_user then
      perform private.audit(p_user, 'server', 'purchase.other_account', jsonb_build_object('purchase_id', v_p.purchase_id));
      return jsonb_build_object('ok', false, 'error', 'owned_by_other_account', 'purchase_id', v_p.purchase_id);
    end if;
    if v_p.product_id <> p_product_id then
      return jsonb_build_object('ok', false, 'error', 'product_mismatch');
    end if;
    if v_p.state in ('refunded', 'canceled') then
      return jsonb_build_object('ok', false, 'error', 'purchase_' || v_p.state);
    end if;
    if v_p.state = 'pending' and p_state = 'verified' then
      update public.purchases
         set state        = 'verified',
             verified_at  = now(),
             order_id     = coalesce(p_order_id, order_id),
             purchased_at = coalesce(p_purchased_at, purchased_at),
             google_raw   = coalesce(p_google_raw, google_raw)
       where purchase_id = v_p.purchase_id
      returning * into v_p;
      v_new := true;
    end if;
  else
    insert into public.purchases (user_id, product_id, purchase_token, order_id, obfuscated_account_id, state,
                                  is_test, quantity, price_micros, currency, purchased_at, verified_at, google_raw)
    values (p_user, p_product_id, p_purchase_token, p_order_id, p_obfuscated_account_id, p_state,
            p_is_test, coalesce(p_quantity, 1), p_price_micros, p_currency, p_purchased_at,
            case when p_state = 'verified' then now() end, p_google_raw)
    returning * into v_p;
    v_new := true;
  end if;

  if v_p.state <> 'pending' then
    perform private.grant_purchase(v_p.purchase_id);
  end if;
  if v_new then
    perform private.audit(p_user, 'server', 'purchase.recorded',
      jsonb_build_object('purchase_id', v_p.purchase_id, 'product_id', v_p.product_id,
                         'state', v_p.state, 'is_test', v_p.is_test));
  end if;
  return jsonb_build_object(
    'ok', true, 'purchase_id', v_p.purchase_id, 'state', v_p.state, 'kind', v_kind,
    'needs_ack', v_kind <> 'consumable' and v_p.state = 'verified' and v_p.acknowledged_at is null,
    'needs_consume', v_kind = 'consumable' and v_p.state in ('verified', 'acknowledged') and v_p.consumed_at is null,
    'entitlements', to_jsonb(private.entitlement_keys(p_user)),
    'gems', private.gem_balance(p_user));
end
$$;

-- Depois de avisar o Google: p_step = 'acknowledged' (permanente) ou 'consumed' (gemas).
create or replace function public.srv_mark_purchase(p_purchase_token text, p_step text)
returns jsonb
language plpgsql
set search_path = ''
as $$
declare
  v_state text;
begin
  if p_step not in ('acknowledged', 'consumed') then
    raise exception 'p_step deve ser acknowledged ou consumed' using errcode = '22023';
  end if;
  update public.purchases
     set acknowledged_at = case when p_step = 'acknowledged' then coalesce(acknowledged_at, now()) else acknowledged_at end,
         consumed_at     = case when p_step = 'consumed' then coalesce(consumed_at, now()) else consumed_at end,
         state           = case when state in ('verified', 'acknowledged') then p_step else state end
   where purchase_token = p_purchase_token
  returning state into v_state;
  if v_state is null then
    return jsonb_build_object('ok', false, 'error', 'unknown_purchase');
  end if;
  return jsonb_build_object('ok', true, 'state', v_state);
end
$$;

-- Estorno / cancelamento vindo do Google (Voided Purchases API ou aviso em tempo real).
-- Marca a compra, tira os direitos e lança gemas negativas (o saldo pode ficar negativo).
create or replace function public.srv_revoke_purchase(p_purchase_token text, p_reason text default 'refund')
returns jsonb
language plpgsql
set search_path = ''
as $$
declare
  v_p       public.purchases%rowtype;
  v_gems    bigint;
  v_refunds integer;
begin
  if p_reason not in ('refund', 'chargeback', 'canceled', 'admin') then
    raise exception 'p_reason inválido' using errcode = '22023';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('purchase:' || p_purchase_token, 0));
  select * into v_p from public.purchases where purchase_token = p_purchase_token for update;
  if not found then
    return jsonb_build_object('ok', false, 'error', 'unknown_purchase');
  end if;
  if v_p.state in ('refunded', 'canceled') then
    return jsonb_build_object('ok', true, 'duplicate', true, 'state', v_p.state);
  end if;
  update public.purchases
     set state = case when p_reason = 'canceled' then 'canceled' else 'refunded' end,
         refunded_at = now()
   where purchase_id = v_p.purchase_id;
  update public.entitlements
     set status = 'revoked', revoked_at = now(), revoke_reason = p_reason
   where purchase_id = v_p.purchase_id and status = 'active';
  if v_p.user_id is not null then
    select coalesce(sum(l.delta), 0) into v_gems
      from public.gem_ledger l where l.purchase_id = v_p.purchase_id and l.reason = 'purchase';
    if v_gems > 0 then
      insert into public.gem_ledger (user_id, delta, reason, purchase_id, idempotency_key)
      values (v_p.user_id, -v_gems, 'refund', v_p.purchase_id, 'refund:' || v_p.purchase_id)
      on conflict (idempotency_key) do nothing;
    end if;
    select count(*) into v_refunds from public.purchases
     where user_id = v_p.user_id and state in ('refunded', 'canceled') and refunded_at > now() - interval '365 days';
    if v_refunds >= 3 then
      perform private.audit(v_p.user_id, 'server', 'purchase.many_refunds', jsonb_build_object('count', v_refunds));
    end if;
  end if;
  perform private.audit(v_p.user_id, 'server', 'purchase.revoked',
                        jsonb_build_object('purchase_id', v_p.purchase_id, 'reason', p_reason));
  return jsonb_build_object('ok', true, 'state', case when p_reason = 'canceled' then 'canceled' else 'refunded' end);
end
$$;

-- "Restaurar compras": recibo conhecido de OUTRA conta nossa passa para esta (só item permanente,
-- no máximo N vezes por ano por recibo; N em game_config store.limits). O servidor só chama isto
-- depois de conferir no Google que o recibo está na conta Google do aparelho que pediu.
create or replace function public.srv_transfer_purchase(p_purchase_token text, p_to_user uuid)
returns jsonb
language plpgsql
set search_path = ''
as $$
declare
  v_p     public.purchases%rowtype;
  v_kind  text;
  v_max   integer := coalesce((private.config('store.limits', '{}'::jsonb) ->> 'max_transfers_per_year')::int, 3);
  v_count integer;
begin
  perform pg_advisory_xact_lock(hashtextextended('purchase:' || p_purchase_token, 0));
  select * into v_p from public.purchases where purchase_token = p_purchase_token for update;
  if not found then
    return jsonb_build_object('ok', false, 'error', 'unknown_purchase');
  end if;
  if v_p.user_id = p_to_user then
    return jsonb_build_object('ok', true, 'duplicate', true);
  end if;
  if not exists (select 1 from public.player_profiles where user_id = p_to_user and status in ('active', 'deletion_pending')) then
    return jsonb_build_object('ok', false, 'error', 'no_profile');
  end if;
  select pr.kind into v_kind from public.products pr where pr.product_id = v_p.product_id;
  if v_kind <> 'permanent' then
    return jsonb_build_object('ok', false, 'error', 'not_transferable');
  end if;
  if v_p.state not in ('verified', 'acknowledged') then
    return jsonb_build_object('ok', false, 'error', 'purchase_' || v_p.state);
  end if;
  select count(*) into v_count from public.audit_log a
   where a.action = 'purchase.transfer' and a.at > now() - interval '365 days'
     and a.detail ->> 'purchase_id' = v_p.purchase_id::text;
  if v_count >= v_max then
    return jsonb_build_object('ok', false, 'error', 'transfer_limit');
  end if;
  update public.purchases set user_id = p_to_user where purchase_id = v_p.purchase_id;
  update public.entitlements set user_id = p_to_user where purchase_id = v_p.purchase_id;
  perform private.grant_purchase(v_p.purchase_id);
  perform private.audit(p_to_user, 'server', 'purchase.transfer',
                        jsonb_build_object('purchase_id', v_p.purchase_id, 'from', v_p.user_id));
  return jsonb_build_object('ok', true, 'entitlements', to_jsonb(private.entitlement_keys(p_to_user)));
end
$$;

-- Direito sem compra: tester, legacy (quem já usava), presente, passe, admin.
create or replace function public.srv_grant_entitlement(
  p_user uuid, p_key text, p_source text, p_note text default null)
returns jsonb
language plpgsql
set search_path = ''
as $$
begin
  if p_source not in ('tester', 'legacy', 'gift', 'pass', 'admin') then
    raise exception 'p_source inválido (compra usa srv_record_purchase)' using errcode = '22023';
  end if;
  insert into public.entitlements (user_id, entitlement_key, source, note)
  values (p_user, p_key, p_source, p_note)
  on conflict (user_id, entitlement_key, source) where purchase_id is null and status = 'active' do nothing;
  perform private.audit(p_user, 'server', 'entitlement.granted', jsonb_build_object('key', p_key, 'source', p_source));
  return jsonb_build_object('ok', true, 'entitlements', to_jsonb(private.entitlement_keys(p_user)));
exception when foreign_key_violation then
  return jsonb_build_object('ok', false, 'error', 'no_profile');
end
$$;

create or replace function public.srv_revoke_entitlement(
  p_user uuid, p_key text, p_source text, p_reason text default 'admin')
returns jsonb
language plpgsql
set search_path = ''
as $$
declare
  v_n integer;
begin
  update public.entitlements
     set status = 'revoked', revoked_at = now(), revoke_reason = p_reason
   where user_id = p_user and entitlement_key = p_key and source = p_source
     and purchase_id is null and status = 'active';
  get diagnostics v_n = row_count;
  if v_n > 0 then
    perform private.audit(p_user, 'server', 'entitlement.revoked',
                          jsonb_build_object('key', p_key, 'source', p_source, 'reason', p_reason));
  end if;
  return jsonb_build_object('ok', true, 'revoked', v_n, 'entitlements', to_jsonb(private.entitlement_keys(p_user)));
end
$$;

create or replace function public.srv_set_role(p_user uuid, p_role text)
returns jsonb
language plpgsql
set search_path = ''
as $$
declare
  v_old text;
begin
  select role into v_old from public.player_profiles where user_id = p_user for update;
  if v_old is null then
    return jsonb_build_object('ok', false, 'error', 'no_profile');
  end if;
  update public.player_profiles set role = p_role where user_id = p_user;
  perform private.audit(p_user, 'admin', 'account.role', jsonb_build_object('from', v_old, 'to', p_role));
  return jsonb_build_object('ok', true, 'role', p_role);
end
$$;

-- Gastar gemas (atalho de espera). Confere saldo e teto por dia. p_idempotency_key: o servidor
-- monta uma chave única por ação (ex.: 'spend:<user>:<id da ação>'); repetir não cobra de novo.
create or replace function public.srv_spend_gems(
  p_user uuid, p_amount integer, p_reason text, p_idempotency_key text)
returns jsonb
language plpgsql
set search_path = ''
as $$
declare
  v_rules jsonb := private.config('gems.rules', '{}'::jsonb);
  v_tz    text;
  v_cap   integer;
  v_used  integer;
  v_owner uuid;
  v_bal   bigint;
begin
  if p_amount is null or p_amount <= 0 then
    raise exception 'p_amount deve ser > 0' using errcode = '22023';
  end if;
  if p_reason not in ('refuel', 'rush_repair', 'recover_pay') then
    raise exception 'p_reason inválido' using errcode = '22023';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('gems:' || p_user::text, 0));
  select l.user_id into v_owner from public.gem_ledger l where l.idempotency_key = p_idempotency_key;
  if found then
    if v_owner is distinct from p_user then
      return jsonb_build_object('ok', false, 'error', 'idempotency_key_in_use');
    end if;
    return jsonb_build_object('ok', true, 'duplicate', true, 'gems', private.gem_balance(p_user));
  end if;
  v_cap := (v_rules -> 'daily_caps' ->> p_reason)::int;
  if v_cap is not null then
    v_tz := coalesce(v_rules ->> 'timezone', 'America/Sao_Paulo');
    select count(*) into v_used from public.gem_ledger l
     where l.user_id = p_user and l.reason = p_reason
       and (l.created_at at time zone v_tz)::date = (now() at time zone v_tz)::date;
    if v_used >= v_cap then
      return jsonb_build_object('ok', false, 'error', 'daily_cap', 'cap', v_cap);
    end if;
  end if;
  v_bal := private.gem_balance(p_user);
  if v_bal < p_amount then
    return jsonb_build_object('ok', false, 'error', 'insufficient_gems', 'gems', v_bal);
  end if;
  insert into public.gem_ledger (user_id, delta, reason, idempotency_key)
  values (p_user, -p_amount, p_reason, p_idempotency_key);
  return jsonb_build_object('ok', true, 'gems', v_bal - p_amount);
exception when foreign_key_violation then
  return jsonb_build_object('ok', false, 'error', 'no_profile');
end
$$;

-- Juntar contas ("qual progresso manter?"): p_from fica arquivada (status merged), p_into continua.
-- Compras, direitos e gemas de p_from passam para p_into (compra nunca se perde).
-- ¥, Fama e peças NUNCA se somam: vale o save escolhido (p_keep_save = 'into' ou 'from').
-- O servidor só chama isto depois de conferir os DOIS JWT (o do convidado e o do Google).
create or replace function public.srv_merge_accounts(p_from uuid, p_into uuid, p_keep_save text default 'into')
returns jsonb
language plpgsql
set search_path = ''
as $$
declare
  v_from   public.player_profiles%rowtype;
  v_into   public.player_profiles%rowtype;
  v_gems   bigint;
  v_legacy text;
begin
  if p_from is null or p_into is null or p_from = p_into then
    raise exception 'contas inválidas' using errcode = '22023';
  end if;
  if p_keep_save not in ('into', 'from') then
    raise exception 'p_keep_save deve ser into ou from' using errcode = '22023';
  end if;
  perform 1 from public.player_profiles where user_id in (p_from, p_into) order by user_id for update;
  select * into v_from from public.player_profiles where user_id = p_from;
  select * into v_into from public.player_profiles where user_id = p_into;
  if v_from.user_id is null or v_into.user_id is null then
    return jsonb_build_object('ok', false, 'error', 'no_profile');
  end if;
  if v_from.status = 'merged' or v_into.status in ('merged', 'banned') then
    return jsonb_build_object('ok', false, 'error', 'bad_status');
  end if;

  update public.purchases set user_id = p_into where user_id = p_from;
  update public.entitlements set user_id = p_into where user_id = p_from and purchase_id is not null;
  update public.entitlements e
     set status = 'revoked', revoked_at = now(), revoke_reason = 'merge'
   where e.user_id = p_from and e.purchase_id is null and e.status = 'active'
     and exists (select 1 from public.entitlements t
                  where t.user_id = p_into and t.entitlement_key = e.entitlement_key
                    and t.source = e.source and t.purchase_id is null and t.status = 'active');
  update public.entitlements set user_id = p_into
   where user_id = p_from and purchase_id is null and status = 'active';

  v_gems := private.gem_balance(p_from);
  if v_gems <> 0 then
    insert into public.gem_ledger (user_id, delta, reason, idempotency_key)
    values (p_from, -v_gems, 'merge_out', 'merge_out:' || p_from || ':' || p_into),
           (p_into,  v_gems, 'merge_in',  'merge_in:'  || p_from || ':' || p_into);
  end if;

  if p_keep_save = 'from' then
    insert into public.player_saves as s (user_id, rev, save_version, profile)
    select p_into,
           greatest(f.rev, coalesce((select t.rev from public.player_saves t where t.user_id = p_into), 0)) + 1,
           f.save_version, f.profile
      from public.player_saves f where f.user_id = p_from
    on conflict (user_id) do update
       set rev = excluded.rev, save_version = excluded.save_version, profile = excluded.profile;
  end if;

  v_legacy := v_from.legacy_player_code;
  update public.player_profiles
     set status = 'merged', merged_into = p_into, merged_at = now(), legacy_player_code = null
   where user_id = p_from;
  update public.player_profiles
     set legacy_player_code = coalesce(legacy_player_code, v_legacy)
   where user_id = p_into;
  if p_keep_save = 'from' and v_from.onboarded_at is not null then
    update public.player_profiles
       set display_name = v_from.display_name, name_tag = v_from.name_tag,
           protagonist = v_from.protagonist, starting_cab = v_from.starting_cab,
           starting_body = v_from.starting_body, onboarded_at = coalesce(onboarded_at, v_from.onboarded_at)
     where user_id = p_into;
  end if;

  perform private.audit(p_into, 'server', 'account.merged',
                        jsonb_build_object('from', p_from, 'keep_save', p_keep_save, 'gems_moved', v_gems));
  return jsonb_build_object('ok', true, 'entitlements', to_jsonb(private.entitlement_keys(p_into)),
                            'gems', private.gem_balance(p_into));
end
$$;

-- Depois que o servidor apagou o usuário no Supabase Auth (API de admin), marca o pedido como feito.
create or replace function public.srv_mark_deletion_done(p_request_id bigint, p_note text default null)
returns jsonb
language plpgsql
set search_path = ''
as $$
begin
  update public.account_deletion_requests
     set status = 'done', done_at = now(), note = coalesce(p_note, note)
   where request_id = p_request_id and status = 'pending';
  if not found then
    return jsonb_build_object('ok', false, 'error', 'not_pending');
  end if;
  perform private.audit(null, 'server', 'account.deleted', jsonb_build_object('request_id', p_request_id));
  return jsonb_build_object('ok', true);
end
$$;

-- -------------------------------------------------------------------------------------
-- 4. Funções do CLIENTE (o jogador logado chama com o próprio JWT).
--    SECURITY DEFINER só onde precisa escrever; sempre usam auth.uid(), nunca um id de parâmetro.
-- -------------------------------------------------------------------------------------

-- Pedir a exclusão da conta (botão no app ou página web logada). Pode chamar várias vezes.
create or replace function public.request_account_deletion(p_via text default 'app')
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid   uuid := auth.uid();
  v_at    timestamptz;
  v_grace integer := coalesce((private.config('account.deletion', '{}'::jsonb) ->> 'grace_days')::int, 7);
begin
  if v_uid is null then
    raise exception 'login necessário' using errcode = '42501';
  end if;
  if p_via not in ('app', 'web') then
    raise exception 'p_via deve ser app ou web' using errcode = '22023';
  end if;
  if not exists (select 1 from public.player_profiles where user_id = v_uid) then
    return jsonb_build_object('ok', false, 'error', 'no_profile');
  end if;
  insert into public.account_deletion_requests (user_id, via)
  values (v_uid, p_via)
  on conflict (user_id) where status = 'pending' do nothing;
  update public.player_profiles set status = 'deletion_pending' where user_id = v_uid and status = 'active';
  select r.requested_at into v_at from public.account_deletion_requests r
   where r.user_id = v_uid and r.status = 'pending';
  perform private.audit(v_uid, 'client', 'account.deletion_requested', jsonb_build_object('via', p_via));
  return jsonb_build_object('ok', true, 'requested_at', v_at, 'delete_after', v_at + make_interval(days => v_grace));
end
$$;

create or replace function public.cancel_account_deletion()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_n   integer;
begin
  if v_uid is null then
    raise exception 'login necessário' using errcode = '42501';
  end if;
  update public.account_deletion_requests
     set status = 'canceled', canceled_at = now()
   where user_id = v_uid and status = 'pending';
  get diagnostics v_n = row_count;
  update public.player_profiles set status = 'active' where user_id = v_uid and status = 'deletion_pending';
  if v_n > 0 then
    perform private.audit(v_uid, 'client', 'account.deletion_canceled', '{}'::jsonb);
  end if;
  return jsonb_build_object('ok', true, 'canceled', v_n > 0);
end
$$;

-- Meus direitos (inclui "tudo liberado" se a conta for tester). Só da própria conta.
create or replace function public.my_entitlement_keys()
returns text[]
language sql
stable
security definer
set search_path = ''
as $$
  select case when auth.uid() is null then '{}'::text[] else private.entitlement_keys(auth.uid()) end
$$;

-- Lista pública (ranking/nomes): só nome, #número e personagem de quem terminou o cadastro.
-- SECURITY DEFINER de propósito: a tabela de perfis fica fechada e só estas 3 colunas saem.
create or replace function public.public_player_list()
returns table (display_name text, name_tag smallint, protagonist text)
language sql
stable
security definer
set search_path = ''
as $$
  select p.display_name, p.name_tag, p.protagonist
    from public.player_profiles p
   where p.status = 'active' and p.onboarded_at is not null
   order by p.created_at
$$;

-- -------------------------------------------------------------------------------------
-- 5. Views (todas security_invoker: respeitam a RLS de quem consulta)
-- -------------------------------------------------------------------------------------
create or replace view public.public_players with (security_invoker = true) as
  select l.display_name, l.name_tag, l.protagonist from public.public_player_list() l;

create or replace view public.my_purchases with (security_invoker = true) as
  select p.purchase_id, p.product_id, p.state, p.is_test, p.quantity, p.order_id,
         p.purchased_at, p.refunded_at, p.created_at
    from public.purchases p;

create or replace view public.my_gem_balance with (security_invoker = true) as
  select l.user_id, coalesce(sum(l.delta), 0)::bigint as balance
    from public.gem_ledger l
   group by l.user_id;

-- -------------------------------------------------------------------------------------
-- 6. Gatilhos
-- -------------------------------------------------------------------------------------
-- Em auth.users só CRIA se ainda não existe (trocar/apagar trigger lá exige ser dono da tabela).
do $trg$
begin
  if not exists (select 1 from pg_trigger
                  where tgrelid = 'auth.users'::regclass and tgname = 'on_auth_user_created') then
    create trigger on_auth_user_created
      after insert on auth.users
      for each row execute function private.handle_new_user();
  end if;
end
$trg$;

create or replace trigger set_updated_at before update on public.player_profiles
  for each row execute function private.set_updated_at();
create or replace trigger set_updated_at before update on public.player_saves
  for each row execute function private.set_updated_at();
create or replace trigger set_updated_at before update on public.products
  for each row execute function private.set_updated_at();
create or replace trigger set_updated_at before update on public.purchases
  for each row execute function private.set_updated_at();
create or replace trigger set_updated_at before update on public.entitlements
  for each row execute function private.set_updated_at();
create or replace trigger set_updated_at before update on public.game_config
  for each row execute function private.set_updated_at();

create or replace trigger append_only before update on public.gem_ledger
  for each row execute function private.forbid_update();
create or replace trigger append_only before update on public.audit_log
  for each row execute function private.forbid_update();

-- -------------------------------------------------------------------------------------
-- 7. RLS: ligada em todas. Só políticas de LEITURA. Sem política = ninguém do cliente acessa.
--    (service_role ignora RLS; é o servidor.)
-- -------------------------------------------------------------------------------------
alter table public.player_profiles           enable row level security;
alter table public.player_saves              enable row level security;
alter table public.products                  enable row level security;
alter table public.product_grants            enable row level security;
alter table public.purchases                 enable row level security;
alter table public.entitlements              enable row level security;
alter table public.gem_ledger                enable row level security;
alter table public.account_deletion_requests enable row level security;
alter table public.audit_log                 enable row level security;
alter table public.game_config               enable row level security;

drop policy if exists "dono le o proprio perfil" on public.player_profiles;
create policy "dono le o proprio perfil" on public.player_profiles
  for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists "dono le o proprio save" on public.player_saves;
create policy "dono le o proprio save" on public.player_saves
  for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists "todos leem produtos ativos" on public.products;
create policy "todos leem produtos ativos" on public.products
  for select to anon, authenticated using (active);

drop policy if exists "todos leem o que produto ativo entrega" on public.product_grants;
create policy "todos leem o que produto ativo entrega" on public.product_grants
  for select to anon, authenticated
  using (exists (select 1 from public.products p where p.product_id = product_grants.product_id and p.active));

drop policy if exists "dono le as proprias compras" on public.purchases;
create policy "dono le as proprias compras" on public.purchases
  for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists "dono le os proprios direitos" on public.entitlements;
create policy "dono le os proprios direitos" on public.entitlements
  for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists "dono le o proprio extrato de gemas" on public.gem_ledger;
create policy "dono le o proprio extrato de gemas" on public.gem_ledger
  for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists "dono le os proprios pedidos de exclusao" on public.account_deletion_requests;
create policy "dono le os proprios pedidos de exclusao" on public.account_deletion_requests
  for select to authenticated using (user_id = (select auth.uid()));

-- audit_log: de propósito SEM política (o cliente nunca lê).

drop policy if exists "todos leem a config publica" on public.game_config;
create policy "todos leem a config publica" on public.game_config
  for select to anon, authenticated using (is_public);

-- -------------------------------------------------------------------------------------
-- 8. Permissões (defesa em dobro: mesmo que alguém crie uma política errada, o cliente
--    não tem permissão de escrita em tabela nenhuma).
-- -------------------------------------------------------------------------------------
revoke all on table
  public.player_profiles, public.player_saves, public.products, public.product_grants,
  public.purchases, public.entitlements, public.gem_ledger, public.account_deletion_requests,
  public.audit_log, public.game_config,
  public.public_players, public.my_purchases, public.my_gem_balance
from anon, authenticated;

grant all on table
  public.player_profiles, public.player_saves, public.products, public.product_grants,
  public.purchases, public.entitlements, public.gem_ledger, public.account_deletion_requests,
  public.audit_log, public.game_config,
  public.public_players, public.my_purchases, public.my_gem_balance
to service_role;
grant usage, select on all sequences in schema public to service_role;

grant select on table
  public.player_profiles, public.player_saves, public.entitlements, public.gem_ledger,
  public.account_deletion_requests
to authenticated;
-- Compras: o cliente não vê o recibo (token), a conta ofuscada nem a resposta bruta do Google.
grant select (purchase_id, user_id, product_id, state, is_test, quantity, order_id,
              purchased_at, refunded_at, created_at)
  on public.purchases to authenticated;
grant select on table public.products, public.product_grants, public.game_config to anon, authenticated;
grant select on public.public_players to anon, authenticated;
grant select on public.my_purchases, public.my_gem_balance to authenticated;

-- Funções: private só para service_role; srv_* só service_role; as do cliente só para quem logou.
revoke all on all functions in schema private from public, anon, authenticated;
grant execute on all functions in schema private to service_role;

do $grants$
declare
  f record;
begin
  for f in
    select p.oid::regprocedure as sig
      from pg_proc p join pg_namespace n on n.oid = p.pronamespace
     where n.nspname = 'public' and p.proname like 'srv\_%'
  loop
    execute format('revoke all on function %s from public, anon, authenticated', f.sig);
    execute format('grant execute on function %s to service_role', f.sig);
  end loop;
end
$grants$;

revoke all on function public.request_account_deletion(text) from public, anon;
revoke all on function public.cancel_account_deletion() from public, anon;
revoke all on function public.my_entitlement_keys() from public, anon;
grant execute on function public.request_account_deletion(text) to authenticated, service_role;
grant execute on function public.cancel_account_deletion() to authenticated, service_role;
grant execute on function public.my_entitlement_keys() to authenticated, service_role;
revoke all on function public.public_player_list() from public;
grant execute on function public.public_player_list() to anon, authenticated, service_role;

-- -------------------------------------------------------------------------------------
-- 9. Dados iniciais (só entram se ainda não existirem: rodar de novo não apaga edições).
--    PREÇOS = EXEMPLO, "a_confirmar" pelo Marco. Produtos nascem DESLIGADOS (active = false).
-- -------------------------------------------------------------------------------------
insert into public.products (product_id, kind, active, title_key, sort_order, price_hint_brl, price_status, notes) values
  ('cab_americana',   'permanent',  false, 'store.product.cab_americana',   10, 9.99, 'a_confirmar',
   'Cabine americana (só visual). Ligar só depois da licença do Kenworth (T-115) e da auditoria de encaixe (E6b).'),
  ('pack_pinturas_1', 'permanent',  false, 'store.product.pack_pinturas_1', 20, 4.99, 'a_confirmar',
   'Pacote de pinturas especiais (perolado, camaleão...). Ainda não existe no jogo.'),
  ('pack_buzinas_1',  'permanent',  false, 'store.product.pack_buzinas_1',  30, 2.99, 'a_confirmar',
   'Pacote de buzinas (melodias). Ainda não existe no jogo.'),
  ('gems_100',        'consumable', false, 'store.product.gems_100',        40, 4.99, 'a_confirmar',
   'Gemas para pular espera (quantidade e preço a confirmar). Só com a economia nova ligada.')
on conflict (product_id) do nothing;

insert into public.product_grants (product_id, entitlement_key, quantity) values
  ('cab_americana',   'cab:americana', 1),
  ('pack_pinturas_1', 'paint:pack_1',  1),
  ('pack_buzinas_1',  'horn:pack_1',   1),
  ('gems_100',        'gems',          100)
on conflict (product_id, entitlement_key) do nothing;

insert into public.game_config (key, value, is_public, description) values
  ('maintenance',
   '{"enabled": false, "message_key": "maintenance.default", "until": null}', true,
   'Manutenção: com enabled=true o jogo avisa e o servidor recusa entrar online.'),
  ('client.min_version',
   '{"android": "0.0.0", "windows": "0.0.0", "message_key": "update.required"}', true,
   'Versão mínima do jogo por plataforma (abaixo disso: pedir para atualizar). 0.0.0 = sem trava.'),
  ('economy.flags',
   '{"combustivel": false, "reparo_tempo": false, "curva_preco": false, "estrelas": false, "ganchos_anuncio": false, "ganchos_gemas": false}', true,
   'Cópia dos interruptores da economia (game/data/economy/flags.tres). Proposta: o servidor online passa a ler daqui.'),
  ('store.enabled',
   '{"enabled": false}', true,
   'Loja aberta? Fica false até o Marco aprovar preços, licença da americana e o Play Console.'),
  ('store.test_purchases',
   '{"accept_from_anyone": false}', false,
   'Compras de teste (testador de licença) só valem para contas tester/admin, salvo se true.'),
  ('store.limits',
   '{"max_transfers_per_year": 3}', false,
   'Restaurar compras: quantas vezes por ano um mesmo recibo pode mudar de conta.'),
  ('catalog.premium_cabs',
   '{"americana": "cab:americana"}', true,
   'Cabines pagas e a chave de direito que libera cada uma.'),
  ('onboarding.defaults',
   '{"cab": "chata", "body": "leve", "start_bodies": ["leve"], "cabs": ["chata", "jac", "curta", "flat_wide", "flat_quad", "americana"], "protagonists": ["male_protagonist", "female_protagonist"]}', true,
   'Primeira abertura: baú pequeno (leve) grátis e fixo; 5 cabines grátis + americana (paga).'),
  ('name.rules',
   '{"min": 3, "max": 16, "change_cooldown_days": 30, "first_change_free": true}', true,
   'Regras do nome do motorista (o filtro de palavrões fica no servidor Godot).'),
  ('gems.rules',
   '{"timezone": "America/Sao_Paulo", "daily_caps": {"refuel": 2, "recover_pay": 1}}', true,
   'Teto diário de atalhos com gemas (sugestão do plano, a confirmar).'),
  ('account.deletion',
   '{"grace_days": 7, "merged_archive_days": 30}', false,
   'Prazo antes de apagar a conta (a confirmar) e quanto tempo a conta juntada fica arquivada.')
on conflict (key) do nothing;

commit;
