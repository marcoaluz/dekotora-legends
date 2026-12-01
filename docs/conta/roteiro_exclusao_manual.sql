-- =====================================================================================
-- T-542: roteiro MANUAL de exclusão de contas (alternativa quando o pg_cron não estiver disponível ou estiver
-- desligado). Precisa da migração docs/conta/migracoes/003_apagar_contas_7_dias.sql aplicada antes (ela cria as
-- funções mesmo sem pg_cron).
--
-- Frequência: a política promete "apagada em até 7 dias". Rodando 1 vez por semana, uma conta pode esperar até
-- 14 dias. Para cumprir a promessa à mão, rode TODO DIA em que houver pedido pendente (o passo 1 mostra se há).
--
-- Rode no SQL Editor do Supabase UM PASSO POR VEZ (selecione o trecho e use "Run selected").
-- =====================================================================================

-- PASSO 1. Há pedidos pendentes? (só leitura). delete_after = quando o prazo de 7 dias acaba.
select r.request_id, r.via, r.requested_at,
       r.requested_at + interval '7 days' as delete_after,
       p.display_name, p.name_tag, p.friend_code
  from public.account_deletion_requests r
  left join public.player_profiles p on p.user_id = r.user_id
 where r.status = 'pending'
 order by r.requested_at;

-- PASSO 2. Quais já venceram e serão apagados agora? (só leitura; 0 linhas = nada a fazer hoje)
select * from private.accounts_due_for_deletion();

-- PASSO 3. Apagar os vencidos. O certo: {"ok": true, "deleted": N, "already_gone": 0, "failed": 0}.
-- Se "failed" > 0, rode o passo 5 e me mande o resultado (o pedido continua pendente; nada se perde).
select private.purge_deleted_accounts();

-- PASSO 4. Conferir: os pedidos atendidos aparecem como 'done' e sem dono (user_id vazio).
select request_id, via, status, requested_at, done_at, note, user_id
  from public.account_deletion_requests
 order by request_id desc
 limit 10;

-- PASSO 5. (só se houve falha) O código do erro de cada conta que não saiu.
select at, detail from public.audit_log
 where action in ('account.delete_failed', 'account.purge_run')
 order by at desc
 limit 10;

-- -------------------------------------------------------------------------------------
-- PEDIDO POR E-MAIL (página "Excluir conta"): conferida a identidade, registre o pedido com a data de hoje.
-- Troque CODIGO pelo código de amigo informado (8 letras, maiúsculas). O prazo de 7 dias conta a partir de agora;
-- quem apaga depois é a rotina (ou os passos 2 e 3 acima).
-- -------------------------------------------------------------------------------------
-- insert into public.account_deletion_requests (user_id, via, note)
-- select p.user_id, 'email', 'pedido por e-mail'
--   from public.player_profiles p
--  where p.friend_code = 'CODIGO'
--    and not exists (select 1 from public.account_deletion_requests r
--                     where r.user_id = p.user_id and r.status = 'pending');
-- update public.player_profiles set status = 'deletion_pending'
--  where friend_code = 'CODIGO' and status = 'active';

-- Desistência por e-mail (dentro dos 7 dias): troque CODIGO.
-- update public.account_deletion_requests r set status = 'canceled', canceled_at = now()
--   from public.player_profiles p
--  where p.user_id = r.user_id and p.friend_code = 'CODIGO' and r.status = 'pending';
-- update public.player_profiles set status = 'active'
--  where friend_code = 'CODIGO' and status = 'deletion_pending';
