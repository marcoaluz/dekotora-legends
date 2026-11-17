-- =====================================================================================
-- Checagens do esquema de conta (T-441). SOMENTE LEITURA: nada aqui grava no banco.
-- Rode no SQL Editor do Supabase, UMA consulta por vez (selecione o trecho e "Run selected"),
-- ou o arquivo inteiro (o editor mostra só o último resultado).
-- Cada consulta diz o que é o resultado CERTO.
-- =====================================================================================

-- C1. As 10 tabelas existem e TODAS estão com RLS ligada.
--     CERTO: 10 linhas, rls_ligada = true em todas.
select c.relname as tabela, c.relrowsecurity as rls_ligada
  from pg_class c join pg_namespace n on n.oid = c.relnamespace
 where n.nspname = 'public'
   and c.relname in ('player_profiles', 'player_saves', 'products', 'product_grants', 'purchases',
                     'entitlements', 'gem_ledger', 'account_deletion_requests', 'audit_log', 'game_config')
 order by 1;

-- C2. Alguma tabela do schema public SEM RLS? (vale para tabelas criadas depois também)
--     CERTO: 0 linhas.
select c.relname as tabela_sem_rls
  from pg_class c join pg_namespace n on n.oid = c.relnamespace
 where n.nspname = 'public' and c.relkind in ('r', 'p') and not c.relrowsecurity;

-- C3. Políticas existentes.
--     CERTO: 9 políticas, todas com cmd = SELECT (audit_log não tem nenhuma, de propósito).
select tablename as tabela, policyname as politica, cmd, roles, qual as condicao
  from pg_policies
 where schemaname = 'public'
 order by tablename, policyname;

-- C4. Alguma política que deixa o cliente ESCREVER?
--     CERTO: 0 linhas.
select tablename, policyname, cmd, roles
  from pg_policies
 where schemaname = 'public' and cmd <> 'SELECT';

-- C5. O cliente (anon = sem login, authenticated = logado) tem permissão de escrita em alguma tabela?
--     CERTO: 0 linhas.
select c.relname as tabela, r.rolname as papel, p.priv
  from pg_class c
  join pg_namespace n on n.oid = c.relnamespace
  cross join (values ('anon'), ('authenticated')) as r(rolname)
  cross join (values ('INSERT'), ('UPDATE'), ('DELETE'), ('TRUNCATE')) as p(priv)
 where n.nspname = 'public' and c.relkind in ('r', 'p', 'v')
   and has_table_privilege(r.rolname, c.oid, p.priv)
 order by 1, 2, 3;

-- C6. Quem pode LER cada tabela/view (resumo).
--     CERTO: anon lê só products, product_grants, game_config e public_players;
--            authenticated lê também as próprias (perfil, save, direitos, gemas, exclusão, my_*);
--            audit_log: ninguém do cliente. purchases: authenticated = false aqui (lê só colunas, ver C7).
select c.relname as tabela,
       has_table_privilege('anon', c.oid, 'SELECT')          as anon_le,
       has_table_privilege('authenticated', c.oid, 'SELECT') as logado_le
  from pg_class c join pg_namespace n on n.oid = c.relnamespace
 where n.nspname = 'public' and c.relkind in ('r', 'p', 'v')
 order by 1;

-- C7. Colunas secretas das compras escondidas do cliente.
--     CERTO: token_visivel = false, raw_visivel = false, conta_ofuscada_visivel = false, estado_visivel = true.
select has_column_privilege('authenticated', 'public.purchases', 'purchase_token', 'SELECT')        as token_visivel,
       has_column_privilege('authenticated', 'public.purchases', 'google_raw', 'SELECT')            as raw_visivel,
       has_column_privilege('authenticated', 'public.purchases', 'obfuscated_account_id', 'SELECT') as conta_ofuscada_visivel,
       has_column_privilege('authenticated', 'public.purchases', 'state', 'SELECT')                 as estado_visivel;

-- C8. Funções: SECURITY DEFINER e search_path fixo.
--     CERTO: toda linha com search_path_fixo = true. security_definer = true só em:
--            handle_new_user, request_account_deletion, cancel_account_deletion,
--            my_entitlement_keys, public_player_list.
select n.nspname as schema, p.proname as funcao, p.prosecdef as security_definer,
       coalesce(array_to_string(p.proconfig, ','), '') like '%search_path=%' as search_path_fixo
  from pg_proc p join pg_namespace n on n.oid = p.pronamespace
 where n.nspname in ('public', 'private')
 order by 1, 2;

-- C9. Funções do servidor (srv_*) ou internas (private) executáveis pelo cliente?
--     CERTO: 0 linhas.
select n.nspname as schema, p.proname as funcao, r.rolname as papel
  from pg_proc p
  join pg_namespace n on n.oid = p.pronamespace
  cross join (values ('anon'), ('authenticated')) as r(rolname)
 where (n.nspname = 'private' or (n.nspname = 'public' and p.proname like 'srv\_%'))
   and has_function_privilege(r.rolname, p.oid, 'EXECUTE')
 order by 1, 2, 3;

-- C10. Funções do cliente: quem executa.
--      CERTO: request/cancel_account_deletion e my_entitlement_keys: anon = false, logado = true;
--             public_player_list: anon = true, logado = true.
select p.proname as funcao,
       has_function_privilege('anon', p.oid, 'EXECUTE')          as anon_executa,
       has_function_privilege('authenticated', p.oid, 'EXECUTE') as logado_executa
  from pg_proc p join pg_namespace n on n.oid = p.pronamespace
 where n.nspname = 'public'
   and p.proname in ('request_account_deletion', 'cancel_account_deletion', 'my_entitlement_keys', 'public_player_list')
 order by 1;

-- C11. Views respeitam a RLS de quem consulta (security_invoker).
--      CERTO: 3 linhas, todas com security_invoker=true em opcoes.
select c.relname as view, c.reloptions as opcoes
  from pg_class c join pg_namespace n on n.oid = c.relnamespace
 where n.nspname = 'public' and c.relkind = 'v'
 order by 1;

-- C12. Gatilhos.
--      CERTO: on_auth_user_created em auth.users; set_updated_at em 6 tabelas;
--             append_only em gem_ledger e audit_log.
select t.tgrelid::regclass as tabela, t.tgname as gatilho, t.tgfoid::regprocedure as funcao, t.tgenabled as ligado
  from pg_trigger t
 where not t.tgisinternal
   and (t.tgrelid = 'auth.users'::regclass
        or t.tgrelid in (select c.oid from pg_class c join pg_namespace n on n.oid = c.relnamespace
                          where n.nspname = 'public'))
 order by 1, 2;

-- C13. Todo usuário do Auth tem perfil? (o gatilho de cadastro funcionou)
--      CERTO: 0.
select count(*) as usuarios_sem_perfil
  from auth.users u
  left join public.player_profiles p on p.user_id = u.id
 where p.user_id is null;

-- C14. Índices das tabelas novas.
--      CERTO: inclui purchases_token_uq, gem_ledger_idem_uq, player_profiles_name_tag_uq,
--             entitlements_purchase_key_uq, adr_one_pending_uq.
select tablename as tabela, indexname as indice
  from pg_indexes
 where schemaname = 'public'
   and tablename in ('player_profiles', 'player_saves', 'products', 'product_grants', 'purchases',
                     'entitlements', 'gem_ledger', 'account_deletion_requests', 'audit_log', 'game_config')
 order by 1, 2;

-- C15. Dados iniciais (catálogo e config).
--      CERTO: 4 produtos com active = false e price_status = a_confirmar; 11 chaves de config.
select product_id, kind, active, price_hint_brl, price_status from public.products order by sort_order;
select product_id, entitlement_key, quantity from public.product_grants order by product_id;
select key, is_public, value from public.game_config order by key;

-- C16. Teste de RLS "fingindo ser o cliente", sem gravar nada (termina em ROLLBACK).
--      Rode as linhas de BEGIN até ROLLBACK juntas (selecione o bloco todo).
--      Parte A, sem login (anon). CERTO: config_visivel = 8 (só as públicas), produtos_visiveis = 0
--      (todos nascem desligados), nomes_publicos = quantos já terminaram o cadastro.
--      (Perfis, saves e compras nem aparecem para anon: o C6 mostra "anon_le = false".)
begin;
set local role anon;
select (select count(*) from public.game_config)    as config_visivel,
       (select count(*) from public.products)       as produtos_visiveis,
       (select count(*) from public.public_players) as nomes_publicos;
rollback;

--      Parte B, logado como o PRIMEIRO usuário do Auth (se ainda não houver usuário, tudo dá 0).
--      CERTO: perfis_visiveis = 1 (só o próprio) e perfis_de_outros = 0; direitos/compras/gemas de outros = 0.
begin;
select set_config('request.jwt.claims',
                  coalesce((select json_build_object('sub', u.id::text, 'role', 'authenticated')::text
                              from auth.users u order by u.created_at limit 1), '{}'),
                  true);
set local role authenticated;
select (select count(*) from public.player_profiles)                                   as perfis_visiveis,
       (select count(*) from public.player_profiles where user_id <> auth.uid())       as perfis_de_outros,
       (select count(*) from public.entitlements where user_id <> auth.uid())          as direitos_de_outros,
       (select count(*) from public.gem_ledger where user_id <> auth.uid())            as gemas_de_outros,
       (select count(*) from public.my_purchases)                                      as minhas_compras,
       (select count(*) from public.public_players)                                    as nomes_publicos;
rollback;
